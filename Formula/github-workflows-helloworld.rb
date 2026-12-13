class GithubWorkflowsHelloworld < Formula
  desc "Hello, World! From GitHub, and elsewhere"
  homepage "https://github.com/gportay/github-workflows"
  url "https://github.com/gportay/github-workflows/archive/refs/tags/v13.tar.gz"
  sha256 "3933959c0a59f71f6c4eea3ffe2e75895c3265124b45411249fd26e347cd3341"
  license "Unlicense"
  head "https://github.com/gportay/github-workflows.git", branch: "main"

  def install
    system "make"
    system "make", "test"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    assert_equal "Hello World!\n", pipe_output(bin/"helloworld")
  end
end
