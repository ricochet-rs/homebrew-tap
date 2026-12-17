class Ricochet < Formula
  desc "Put R & Julia in production"
  homepage "https://github.com/ricochet-rs/cli"
  url "https://github.com/ricochet-rs/cli/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "a8c04523e0244fdcc17f46f2902c216ea0c6b50d4800115d8b790b45b5424c5d"
  license "AGPL-3.0-or-later"
  head "https://github.com/ricochet-rs/cli.git", branch: "main"

  bottle do
    root_url "https://github.com/ricochet-rs/homebrew-tap/releases/download/v1.6.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c461abb9f2f616f8a42148818a329a8efaa59a40c49a1c2b7a40483d348da299"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6f1c75d1e396885b0f4f5d24bfeff320e4c41ed0412b2ee155ad20a45690bc46"
  end

  # Private dependency - fetched separately with auth
  resource "ricochet-core" do
    url "https://github.com/ricochet-rs/ricochet.git",
        revision: "72960617402b648273cb9ec8761d7a487c249c2a",
        using: :git
  end

  depends_on "rust" => :build

  # Pass through environment for git auth (private dependencies)
  env :std

  def install
    # Stage the private dependency locally
    (buildpath/"deps/ricochet").install resource("ricochet-core")

    # Patch the git dependency to use local path
    File.open(buildpath/".cargo/config.toml", "a") do |f|
      f.puts <<~TOML

        [patch."https://github.com/ricochet-rs/ricochet"]
        ricochet-core = { path = "#{buildpath}/deps/ricochet/ricochet-core" }
      TOML
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "ricochet", shell_output("#{bin}/ricochet --help")
    system bin/"ricochet", "--version"
  end
end
