cask "ricochet-app" do
  version "0.3.0"
  sha256 "6fa94b2a0a37e986d7dd601115fc0e9b0268c2f79638ea887e9bb9cee05a48f6"

  url "https://github.com/ricochet-rs/app/releases/download/v#{version}/ricochet-#{version}.dmg",
      verified: "github.com/ricochet-rs/app/"
  name "ricochet"
  desc "Install and run the ricochet data science deployment platform"
  homepage "https://ricochet.rs/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "ricochet.app"

  uninstall launchctl: "rs.ricochet.server",
            quit:      "rs.ricochet.mac"

  zap trash: [
    "~/.local/bin/ricochet-server",
    "~/.local/share/ricochet",
    "~/Library/Application Support/Ricochet",
  ]
end
