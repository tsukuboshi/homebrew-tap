class Ccdig < Formula
  desc "Pull shareable logs out of Claude Code session transcripts"
  homepage "https://github.com/tsukuboshi/ccdig"
  # .github/scripts/update-formula.sh rewrites the url and sha256 lines to
  # point at a new release. Homebrew reads the version from the url.
  url "https://github.com/tsukuboshi/ccdig/releases/download/v0.1.1/ccdig-aarch64-apple-darwin.tar.gz"
  sha256 "4bf46b3dc496e1150c527f3d27ee03bf5c5e74825cb16d43465a21d60380d524"
  license "MIT"

  # Releases carry a binary for macOS on Apple silicon only.
  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "ccdig"
  end

  test do
    assert_match "ccdig v#{version}", shell_output("#{bin}/ccdig version")

    # A transcript of one prompt, laid out as Claude Code writes them.
    (testpath/"projects/-Users-alice-shop/dddddddd-dddd-4ddd-8ddd-dddddddddddd.jsonl").write <<~JSON
      {"type":"user","uuid":"d-1","sessionId":"dddddddd-dddd-4ddd-8ddd-dddddddddddd","timestamp":"2026-10-13T02:00:00.000Z","cwd":"/Users/alice/shop","gitBranch":"main","origin":{"kind":"human"},"message":{"role":"user","content":"add a cart"}}
    JSON
    output = shell_output("#{bin}/ccdig records --root #{testpath}/projects --type prompt")
    assert_equal "add a cart", JSON.parse(output)["text"]
  end
end
