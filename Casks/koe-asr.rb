cask "koe-asr" do
  arch arm: "arm64"

  version "0.1.0"
  sha256 "ef01dd04fb86180035d0a5151691728916685e3b927de2157612080d31bb19fb"

  url "https://github.com/shunya1810/koe-asr/releases/download/v#{version}/Koe-ASR-#{arch}.dmg"
  name "Koe ASR"
  desc "Local Japanese speech-to-text, menu bar dictation and live studio for Apple Silicon"
  homepage "https://github.com/shunya1810/koe-asr"

  depends_on macos: ">= :sonoma"
  depends_on arch: :arm64

  app "Koe ASR.app"
  binary "#{appdir}/Koe ASR.app/Contents/MacOS/koe-asr"

  caveats <<~EOS
    Koe ASR.app is ad-hoc signed (not notarized). On first launch, run:
      xattr -cr "/Applications/Koe ASR.app"

    Models are not bundled. Place Cohere Transcribe 2.0 Q8_0 GGUF (and optional
    NVIDIA Sortformer F16 GGUF) in:
      ~/Library/Application Support/koe-asr/models/
  EOS
end
