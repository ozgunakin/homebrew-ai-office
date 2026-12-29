# Homebrew formula for AI Office. Template: the release workflow (.github/workflows/release.yml) fills in
# 0.8.0 and d2b6e49c5aee1d2540e06af35b66d9a9f0e67797e69e862ec5142bd415c13662 on every v* tag and pushes the result to ozgunakin/homebrew-ai-office.
class AiOffice < Formula
  desc "One control surface for your AI work: Claude, ChatGPT, Gemini and Kimi sessions in one place"
  homepage "https://github.com/ozgunakin/ai-office-releases"
  url "https://github.com/ozgunakin/ai-office-releases/releases/download/v0.8.0/ai-office-0.8.0.tar.gz"
  sha256 "d2b6e49c5aee1d2540e06af35b66d9a9f0e67797e69e862ec5142bd415c13662"
  license :cannot_represent

  depends_on :macos
  depends_on "node@22"

  # Leave the prebuilt binaries inside the packages (claude, codex…) untouched
  skip_clean "libexec"

  def install
    node = Formula["node@22"]
    ENV.prepend_path "PATH", node.opt_bin
    # Dependencies are installed here, for this Mac's CPU (providers' binaries included)
    # (the cache is in a hidden folder: Dir["*"] does not copy it into the install)
    system "npm", "ci", "--omit=dev", "--no-audit", "--no-fund", "--cache", buildpath/".npm-cache"
    libexec.install Dir["*"]
    (bin/"ai-office").write_env_script libexec/"bin/ai-office",
      AI_OFFICE_NODE: node.opt_bin/"node",
      AI_OFFICE_APP:  opt_libexec,
      AI_OFFICE_BREW: "1"
  end

  def caveats
    <<~EOS
      Start AI Office (it also starts with your Mac from then on):
        ai-office start
      Then open http://localhost:4320 (on this Mac no key is needed):
        ai-office open
      Check what is missing:
        ai-office doctor
      Update later with:
        ai-office update
      Setup guide, also for AI assistants:
        https://github.com/ozgunakin/homebrew-ai-office#readme
      Your data stays in ~/.ai-office, also after brew uninstall.
    EOS
  end

  test do
    assert_match "ai-office", shell_output("#{bin}/ai-office help")
    assert_match version.to_s, shell_output("#{bin}/ai-office version")
  end
end
