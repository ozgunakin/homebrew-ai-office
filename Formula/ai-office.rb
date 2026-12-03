# Homebrew formula for AI Office. Template: the release workflow (.github/workflows/release.yml) fills in
# 0.4.2 and 551c385df4f98cb825c7f777af7b650ef6f9ebabd0f1f1435f3ee953c9622f99 on every v* tag and pushes the result to ozgunakin/homebrew-ai-office.
class AiOffice < Formula
  desc "One control surface for your AI work: Claude, ChatGPT, Gemini and Kimi sessions in one place"
  homepage "https://github.com/ozgunakin/ai-office-releases"
  url "https://github.com/ozgunakin/ai-office-releases/releases/download/v0.4.2/ai-office-0.4.2.tar.gz"
  sha256 "551c385df4f98cb825c7f777af7b650ef6f9ebabd0f1f1435f3ee953c9622f99"
  license :cannot_represent

  depends_on :macos
  depends_on "node@22"

  # Paketlerin içindeki hazır programlara (claude, codex…) dokunulmasın
  skip_clean "libexec"

  def install
    node = Formula["node@22"]
    ENV.prepend_path "PATH", node.opt_bin
    # Bağımlılıklar burada, bu Mac'in işlemcisine göre iner (sağlayıcıların programları dahil)
    # (önbellek gizli klasörde: Dir["*"] onu kuruluma almaz)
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
      Then open http://localhost:4320 and sign in with the key printed by:
        ai-office token
      Update later with:
        ai-office update
      Your data stays in ~/.ai-office, also after brew uninstall.
    EOS
  end

  test do
    assert_match "ai-office", shell_output("#{bin}/ai-office help")
    assert_match version.to_s, shell_output("#{bin}/ai-office version")
  end
end
