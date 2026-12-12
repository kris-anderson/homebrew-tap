cask "melodious" do
  arch arm: "arm64", intel: "x64"

  version "2.5.0"
  sha256 arm:   "6d388e0f1284fa6485d1ffe394920153aafdbc69cdd889dbbc5972bb35e98649",
         intel: "22e73a825c8b63290aa61ba80a34a5bd3deb4de1512409e648c324e08ec72346"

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
