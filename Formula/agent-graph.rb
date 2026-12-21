class AgentGraph < Formula
  desc "Cross-agent transcript graph extractor, query CLI, and MCP server"
  homepage "https://github.com/The-40-Thieves/agent-graph"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.0/agent-graph-v0.1.0-aarch64-apple-darwin.tar.gz"
    sha256 "58d545a66eaeb398429ae9c040cba503fd588676cd8b32324b80461e63b299a2"
  end

  on_linux do
    on_intel do
      url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.0/agent-graph-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c590852727e313a0464a597999b4ea9631a323f94d36cccab21259011e0ce061"
    end

    on_arm do
      url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.0/agent-graph-v0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3b57e6273943262e830a312210c001e4544e4e728d9886538c92becbb7922c82"
    end
  end

  def install
    bin.install "agent-graph"
    bin.install "agent-graph-mcp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-graph --version")
  end
end
