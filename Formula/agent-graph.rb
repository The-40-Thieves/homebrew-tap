class AgentGraph < Formula
  desc "Cross-agent transcript graph extractor, query CLI, and MCP server"
  homepage "https://github.com/The-40-Thieves/agent-graph"
  version "0.1.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.1/agent-graph-v0.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "19be86aa34fe2065ec2bfaa9ef4b336834c30261aba26c03f3cd8b595cbefd34"
    end

    on_intel do
      url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.1/agent-graph-v0.1.1-x86_64-apple-darwin.tar.gz"
      sha256 "3e103131378aeb8d82532445b24b1e47c32615cebdb27ee83a2ba46b8db7bde4"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.1/agent-graph-v0.1.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d52a33f59e1ef52b7a4f001a9e05dd45d1e56f8e4cfe23f33a1cc82b09156374"
    end

    on_arm do
      url "https://github.com/The-40-Thieves/agent-graph/releases/download/v0.1.1/agent-graph-v0.1.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "781d25395cca885499ed973ee8c8b28276af4fa1b7882ddf681c78b5c9eafca4"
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
