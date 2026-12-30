cask "koe-tts" do
  arch arm: "arm64"

  version "0.1.0"
  sha256 "2e03cc911e7d21457d05739adb530b18d03c5c4da13edcddf11ce539f184cc5d"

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
