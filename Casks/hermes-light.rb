cask "hermes-light" do
  version "1.0.6"
  sha256 "247cb9e072b82f0c751c62ee200b932a46479b4c59d432ebf9f9d5851b2d84c4"

  url "https://github.com/RVZO6/hermes-light/releases/download/v#{version}/HermesLight-#{version}-mac-arm64.zip"
  name "Hermes Light"
  desc "Remote-only Hermes Agent desktop client (unofficial build)"
  homepage "https://github.com/RVZO6/hermes-light"

  depends_on arch: :arm64
  depends_on :macos

  app "Hermes Light.app"

  # The build is ad-hoc signed, so Gatekeeper refuses it while quarantined.
  preflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}/Hermes Light.app"]
  end

  zap trash: [
    "~/Library/Application Support/Hermes Light",
    "~/Library/Logs/Hermes Light",
    "~/Library/Preferences/com.nousresearch.hermes-light.plist",
    "~/Library/Saved Application State/com.nousresearch.hermes-light.savedState",
  ]

  caveats <<~EOS
    Update with `brew upgrade --cask hermes-light`. Connection settings live in
    ~/.hermes and are kept on uninstall.
  EOS
end
