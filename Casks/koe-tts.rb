cask "koe-tts" do
  arch arm: "arm64"

  version "0.1.0"
  sha256 "5cb9b0441e5f1cbab93c5d121cefd48ca3b8a9c25391e102d8e1fca6b4b86bb8"

  url "https://github.com/shunya1810/koe-tts/releases/download/v#{version}/Koe-TTS-#{arch}.dmg"
  name "Koe TTS"
  desc "Local Japanese text-to-speech menu bar reader and studio for Apple Silicon"
  homepage "https://github.com/shunya1810/koe-tts"

  depends_on macos: ">= :sonoma"
  depends_on arch: :arm64

  app "Koe TTS.app"

  caveats <<~EOS
    Koe TTS.app is ad-hoc signed (not notarized). On first launch, run:
      xattr -cr "/Applications/Koe TTS.app"

    Models are not bundled (Sakana AI LongTail-TTS Non-Commercial License).
    Place converted GGUF presets in:
      ~/Library/Application Support/koe-tts/models/
  EOS
end
