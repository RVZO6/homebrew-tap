cask "hermes-light" do
  version "1.0.8"
  sha256 "b91487f41f84e7d987457998992106508f7100de606f63b0093b7304fe12052b"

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
