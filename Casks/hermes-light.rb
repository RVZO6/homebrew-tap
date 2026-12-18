cask "hermes-light" do
  version "1.0.7"
  sha256 "e476ecf409256c161d31300a6ef237b455a34cf5a259e5721034afea581be12c"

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
