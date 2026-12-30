# homebrew-koe

Homebrew tap for [`koe-asr`](https://github.com/shunya1810/koe-asr) and [`koe-tts`](https://github.com/shunya1810/koe-tts) — fast local Japanese speech-to-text and text-to-speech for Apple Silicon Macs (Metal + Apple Neural Engine).

## Install

```sh
brew tap shunya1810/koe
brew trust shunya1810/koe   # required on Homebrew 7+ for third-party taps

# CLI tools (built from source with Apple Silicon Metal + ANE patches)
brew install shunya1810/koe/koe-asr shunya1810/koe/koe-tts

# Native macOS menu bar apps (.app from GitHub Releases DMG)
brew install --cask shunya1810/koe/koe-asr shunya1810/koe/koe-tts
```

## Unsigned Cask App First-Run Note

The `.app` bundles in Releases are ad-hoc signed (not notarized). If macOS Gatekeeper blocks first launch, run:

```sh
xattr -cr "/Applications/Koe ASR.app"
xattr -cr "/Applications/Koe TTS.app"
```

## Model Setup

Model weights are not bundled due to size and third-party model licenses. See each repository's README for one-command model setup:

- `koe-asr`: https://github.com/shunya1810/koe-asr
- `koe-tts`: https://github.com/shunya1810/koe-tts
