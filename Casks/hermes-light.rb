cask "hermes-light" do
  version "1.1.3"
  sha256 "258a8fce3e8569d0ae3d86b637a226af7253aa5e20e0b132e19346c4a416f451"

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
