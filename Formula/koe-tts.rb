class KoeTts < Formula
  desc "Local Japanese text-to-speech optimized for Apple Silicon (Metal + ANE)"
  homepage "https://github.com/shunya1810/koe-tts"
  url "https://github.com/shunya1810/koe-tts/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "d8aa06d4b63d1bd3ac5c47ac9479c6ffd81ac198702f88adf13c1ab34d4a65c7"
  license "MIT"

  depends_on :macos
  depends_on arch: :arm64
  depends_on "cmake" => :build
  depends_on "python@3.12"

  resource "qwentts" do
    url "https://github.com/ServeurpersoCom/qwentts.cpp/archive/f7e9ad57e01b2fb6a3f55785d683e09a19cc0153.tar.gz"
    sha256 "cafacf085110450f7d1699a79048d9b94da8281e9591645e43237f67e99de649"
  end

  resource "ggml" do
    url "https://github.com/ServeurpersoCom/ggml/archive/9b044a1dabb929ba14444fab3fdff5ddebe067ee.tar.gz"
    sha256 "e3f86f7a395835691648aa660bf9c3cb4b79f14d4a9cb978c3911d521be5fb60"
  end

  def install
    qwen_dir = buildpath/"vendor/qwentts.cpp"
    ggml_dir = qwen_dir/"ggml"
    qwen_dir.mkpath
    resource("qwentts").stage qwen_dir
    ggml_dir.mkpath
    resource("ggml").stage ggml_dir

    system "patch", "-p1", "-d", qwen_dir.to_s, "-i", (buildpath/"patches/qwentts.patch").to_s
    system "patch", "-p1", "-d", ggml_dir.to_s, "-i", (buildpath/"patches/ggml.patch").to_s
    cp Dir[buildpath/"patches/ane-codec/*"], qwen_dir/"src"

    ane_mm = qwen_dir/"src/ane-codec.mm"
    inreplace ane_mm,
              'fs::absolute(file).parent_path()/".ane_cache"',
              'fs::absolute(getenv("KOE_CACHE") ? getenv("KOE_CACHE") : ".ane_cache")'

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_BUILD_TYPE=Release", *std_cmake_args
    system "cmake", "--build", "build", "--target", "koe-tts-engine", "koe-tokenize", "quantize", "--parallel"

    (libexec/"build").install "build/koe-tts-engine", "build/koe-tokenize", "build/quantize"
    libexec.install "koe_tts", "web", "scripts", "sources.json", "koe-tts"

    python3 = Formula["python@3.12"].opt_bin/"python3.12"
    (bin/"koe-tts").write <<~EOS
      #!/bin/bash
      export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
      export KOE_TTS_ENGINE="#{libexec}/build/koe-tts-engine"
      export KOE_TTS_WEB_DIR="#{libexec}/web"
      export KOE_TTS_MODELS_DIR="${KOE_TTS_MODELS_DIR:-$HOME/Library/Application Support/koe-tts/models}"
      exec "#{python3}" -m koe_tts.cli "$@"
    EOS
    chmod 0755, bin/"koe-tts"
  end

  def caveats
    <<~EOS
      koe-tts uses Sakana AI LongTail-TTS weights (Non-Commercial License; not bundled).

      Place converted GGUF models in:
        ~/Library/Application Support/koe-tts/models/{bf16,q8,policy-F}/

      Check your Mac's recommended profile:
        koe-tts doctor

      Optional MP3 export (otherwise macOS afconvert M4A is used automatically):
        brew install lame

      For the native macOS menu bar read-aloud app (Option+Shift+Space):
        brew install --cask shunya1810/koe/koe-tts
    EOS
  end

  test do
    output = shell_output("#{bin}/koe-tts doctor")
    assert_match "Apple", output
  end
end
