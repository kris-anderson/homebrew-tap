cask "melodious" do
  arch arm: "arm64", intel: "x64"

  version "2.6.0"
  sha256 arm:   "eeee7a024cafcdc7a265682c69d6f26cf0ba5f9f9f78372b7666815550af2e79",
         intel: "db3bf15c936b57b53f13de7b823e74272078c911f3c518516dca6dd853c8c829"

  url "https://github.com/schlambos/harmony-hub-control/releases/download/v#{version}/Melodious-#{version}-#{arch}.dmg"
  name "Melodious"
  desc "Offline control app for Logitech Harmony hubs"
  homepage "https://github.com/schlambos/harmony-hub-control"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Melodious.app"

  # The app is ad-hoc signed and not notarized, so Gatekeeper refuses it while
  # it carries the quarantine attribute.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-r", "-d", "com.apple.quarantine", "{{appdir}}/Melodious.app"],
        must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/Melodious",
    "~/Library/Logs/Melodious",
    "~/Library/Preferences/app.melodious.desktop.plist",
  ]
end
