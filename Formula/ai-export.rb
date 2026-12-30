class AiExport < Formula
  desc "Export AI harness chats to Markdown and JSON files on disk"
  homepage "https://github.com/bevry-vibes/ai-export"
  version "2026.12.22-1"
  license "RPL-1.5"

  depends_on "bevry-vibes/tap/agent-detect"
  depends_on "gitleaks"
  depends_on "sqlite"

  base = "https://github.com/bevry-vibes/ai-export/releases/download/#{version}"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      depends_on "desert-ant-labs/tap/desertant"
      url "#{base}/ai-export-macos-aarch64"
      sha256 "1ec8669a70cc0f8f130907ad5fd84edbaafd07a7f5bf8baf06d5cdc150b940e5"
    end
  end

  on_linux do
    depends_on "desert-ant-labs/tap/desertant"
    on_arm do
      url "#{base}/ai-export-linux-aarch64"
      sha256 "34f2ca01d337d55358828459c5d897ac1e5091b96272915272ac0fe562b8d7c4"
    end
    on_intel do
      url "#{base}/ai-export-linux-x86_64"
      sha256 "5fa4b2bbd5f73b43c48fef7153762c5a5b446b5b82fd030d3016e5874c63c501"
    end
  end

  def install
    binary = Dir["ai-export-*"].first
    libexec.install binary => "ai-export"
    (bin/"ai-export").write <<~SH
      #!/bin/sh
      export PATH="#{formula_opt_bin("sqlite")}:$PATH"
      exec "#{libexec}/ai-export" "$@"
    SH
    chmod 0755, libexec/"ai-export"
    chmod 0755, bin/"ai-export"
  end

  def caveats
    <<~EOS
      Desert Ant downloads its model weights on first use:
        desertant doctor
        da init
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ai-export --version")
  end
end
