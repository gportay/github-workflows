# Copyright (c) 2026 Gaël PORTAY
# SPDX-License-Identifier: Unlicense
class GithubWorkflowsHelloworld < Formula
  desc "Hello, World! From GitHub, and elsewhere"
  homepage "https://github.com/gportay/github-workflows"
  url "https://github.com/gportay/github-workflows/archive/refs/tags/v12.tar.gz"
  sha256 "2a338aaf9c4cee5d2e52e4d12897459e3a8b84f51be61b8c0fff51ba9a6c2293"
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
