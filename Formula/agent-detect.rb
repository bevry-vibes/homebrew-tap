class AgentDetect < Formula
  desc "Infer the current agent's harness, provider, and model"
  homepage "https://github.com/bevry-vibes/agent-detect"
  version "2026.12.29-1"
  license "RPL-1.5"

  depends_on "sqlite"

  base = "https://github.com/bevry-vibes/agent-detect/releases/download/#{version}"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "#{base}/agent-detect-macos-aarch64"
      sha256 "8e49fcbe5f80a4868bda9a81ad018fcaa5e7e8edca315eda8ea9dfa86c22f3e2"
    end
  end

  on_linux do
    on_arm do
      url "#{base}/agent-detect-linux-aarch64"
      sha256 "1ff7f0c60f36612ccc1c522b79c88cc50abeba14930151b659e4b93f82dc90d0"
    end
    on_intel do
      url "#{base}/agent-detect-linux-x86_64"
      sha256 "8d961eba4b3a3ad32db93e0c18eef9f8fbfabf940ba2eb01f82d71459838a156"
    end
  end

  def install
    binary = Dir["agent-detect-*"].first
    libexec.install binary => "agent-detect"
    (bin/"agent-detect").write <<~SH
      #!/bin/sh
      export PATH="#{formula_opt_bin("sqlite")}:$PATH"
      exec "#{libexec}/agent-detect" "$@"
    SH
    chmod 0755, libexec/"agent-detect"
    chmod 0755, bin/"agent-detect"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-detect --version")
  end
end
