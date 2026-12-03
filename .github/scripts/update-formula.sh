#!/usr/bin/env bash
# Points a formula at a GitHub release of its project, after checking the
# release's asset against the SHA-256 the release lists.
#
# The formula's url line names the project, the release and the asset:
#   url "https://github.com/<owner>/<repo>/releases/download/v<version>/<asset>"
# The asset name must carry no version, so it is the same in every release,
# and each release must list its SHA-256 in <asset>.sha256 next to it.
#
# Without a tag, it asks GitHub for the project's latest release, so it
# needs gh and, in Actions, GH_TOKEN. When the formula already points at the
# release, it changes nothing, and fails if the release now lists another
# SHA-256: a replaced asset needs someone to look at it, not a new checksum.
# With GITHUB_OUTPUT set, it writes version=<version> there when it changed
# the formula, and nothing otherwise.
#
# Usage: .github/scripts/update-formula.sh <formula> [v1.2.3]

set -euo pipefail

error() {
	echo "update-formula.sh: $1" >&2
	exit 1
}

main() {
	local formula=${1:-}
	local tag=${2:-}
	# The name goes into a path below.
	if [[ ! $formula =~ ^[a-z0-9][a-z0-9@._+-]*$ ]]; then
		error "invalid formula name '$formula'; give one such as ccdig"
	fi
	local root file
	root=$(cd "$(dirname "$0")/../.." && pwd)
	file=$root/Formula/$formula.rb
	if [[ ! -f $file ]]; then
		error "no formula $formula in $root/Formula"
	fi

	local line
	line=$(grep -E '^  url "' "$file" || true)
	local pattern='^  url "https://github\.com/([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)/releases/download/v([^/"]+)/([A-Za-z0-9_.+-]+)"$'
	if [[ ! $line =~ $pattern ]]; then
		error "the url line of Formula/$formula.rb names no GitHub release asset"
	fi
	local repo=${BASH_REMATCH[1]}/${BASH_REMATCH[2]}
	local current=${BASH_REMATCH[3]}
	local asset=${BASH_REMATCH[4]}

	if [[ -z $tag ]]; then
		tag=$(gh release view --repo "$repo" --json tagName --jq .tagName)
	fi
	# A release tag as SemVer writes it. It goes into a URL and a sed
	# replacement below, so nothing else may pass. Pre-releases do not:
	# Homebrew reads v1.0.0-rc.1 in the url as 1.0.0, so brew upgrade would
	# not move from it to the real 1.0.0.
	if [[ ! $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
		error "invalid release tag '$tag'; give a release tag such as v1.2.3"
	fi
	local version=${tag#v}

	# Global rather than local: the EXIT trap runs after main has returned.
	tmp=$(mktemp -d)
	trap 'rm -rf -- "$tmp"' EXIT

	local url=https://github.com/$repo/releases/download/$tag/$asset
	local fetch=(curl -fsSL --proto "=https" --proto-redir "=https")
	"${fetch[@]}" -o "$tmp/asset.sha256" "$url.sha256"
	local expected actual
	expected=$(awk '{ print $1; exit }' "$tmp/asset.sha256")

	if [[ $current == "$version" ]]; then
		local pinned
		pinned=$(sed -n 's/^  sha256 "\(.*\)"$/\1/p' "$file")
		if [[ $pinned != "$expected" ]]; then
			error "Formula/$formula.rb pins $tag at SHA-256 $pinned, but $url.sha256 now lists '$expected'; check whether the release asset was replaced before changing the formula"
		fi
		echo "Formula/$formula.rb already points at $tag"
		return
	fi

	"${fetch[@]}" -o "$tmp/asset" "$url"
	actual=$(shasum -a 256 "$tmp/asset" | awk '{ print $1 }')
	if [[ ! $actual =~ ^[0-9a-f]{64}$ || $actual != "$expected" ]]; then
		error "the SHA-256 of $asset is $actual, but $url.sha256 lists '$expected'"
	fi

	# The url is built from the parts the patterns above allow and the
	# SHA-256 is hex, so neither holds a | or a character sed would read as
	# part of the replacement.
	sed \
		-e "s|^  url \".*\"$|  url \"$url\"|" \
		-e "s|^  sha256 \".*\"$|  sha256 \"$actual\"|" \
		"$file" >"$tmp/formula.rb"
	local changed
	changed=$(grep -cF -e "url \"$url\"" -e "sha256 \"$actual\"" "$tmp/formula.rb" || true)
	if [[ $changed != 2 ]]; then
		error "could not rewrite the url and sha256 lines of Formula/$formula.rb"
	fi
	cat "$tmp/formula.rb" >"$file"

	echo "Pointed Formula/$formula.rb at $tag"
	if [[ -n ${GITHUB_OUTPUT:-} ]]; then
		echo "version=$version" >>"$GITHUB_OUTPUT"
	fi
}

# Called last, so a script cut short runs nothing.
main "$@"
