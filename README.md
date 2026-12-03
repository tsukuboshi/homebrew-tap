# tsukuboshi/homebrew-tap

Homebrew formulae for tools by tsukuboshi.

## Install

```sh
brew install tsukuboshi/tap/<formula>
```

Homebrew adds this tap first, and trusts only the formula it installs.
`brew upgrade <formula>` installs a newer release later. To install by the
short name after `brew tap tsukuboshi/tap`, trust the formula first:

```sh
brew trust --formula tsukuboshi/tap/<formula>
```

In a `Brewfile` for `brew bundle`:

```ruby
tap "tsukuboshi/tap"
brew "tsukuboshi/tap/<formula>"
```

| Formula | What it installs | Platforms |
| --- | --- | --- |
| `ccdig` | The prebuilt binary of each [ccdig](https://github.com/tsukuboshi/ccdig) release | macOS on Apple silicon |

## How the formulae are updated

After a release of a formula's project, run the
[Update formula](.github/workflows/update-formula.yml) workflow from the
Actions tab and pick the formula. When the project has a newer release
than the formula points at, it checks the release's asset against the
SHA-256 the release lists, points the formula at it, installs and tests
it, and commits the formula.

To point a formula at a release by hand:

```sh
.github/scripts/update-formula.sh ccdig v0.1.0
```

A formula can be updated this way when its url names an asset of a
GitHub release whose name carries no version, and each release lists the
asset's SHA-256 in a file of the same name with `.sha256` added. Add its
name to the choices of the workflow's `formula` input.

## License

[MIT](LICENSE)
