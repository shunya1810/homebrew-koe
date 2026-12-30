class KoeAsr < Formula
  desc "Local Japanese speech-to-text and speaker diarization for Apple Silicon"
  homepage "https://github.com/shunya1810/koe-asr"
  url "https://github.com/shunya1810/koe-asr/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "4cc19f60878dd421e8134e2ba18b3d2a6fd571f187d0f23c48bc2766b069b374"
  license "MIT"

  depends_on :macos
  depends_on arch: :arm64
  depends_on "cmake" => :build
  depends_on "pkg-config" => :build
  depends_on "libevent"

  resource "transcribe" do
    url "https://github.com/handy-computer/transcribe.cpp/archive/fcdf11ce393741db1bf7a84c9d3b6d74c6684866.tar.gz"
    sha256 "2549f11a50447b95db742844b0c1f7c9eb4a9fa9408aa23ff800e34aa7a1a8a2"
  end

  def install
    vendor_dir = buildpath/"vendor/transcribe.cpp"
    vendor_dir.mkpath
    resource("transcribe").stage vendor_dir

    system "patch", "-p1", "-d", vendor_dir.to_s, "-i", (buildpath/"patches/transcribe.patch").to_s
    cp_r Dir[buildpath/"patches/ane/*"], vendor_dir

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_BUILD_TYPE=Release", *std_cmake_args
    system "cmake", "--build", "build", "--parallel"

    libexec.install "build/koe-asr"
    (libexec/"web").install Dir["web/*"]
    (libexec/"scripts").install Dir["scripts/*"]
    libexec.install "sources.json"

    (bin/"koe-asr").write <<~EOS
      #!/bin/bash
      exec "#{libexec}/koe-asr" "$@"
    EOS
    chmod 0755, bin/"koe-asr"
  end

  def caveats
    <<~EOS
      koe-asr requires local GGUF models (not bundled):
        - Cohere Transcribe 2.0 Q8_0 (Apache-2.0)
        - Optional: NVIDIA Sortformer v2.1 F16 (NVIDIA Open Model License)

      Place models in:
        ~/Library/Application Support/koe-asr/models/

      Or check your environment:
        koe-asr doctor

      For the native macOS menu bar dictation app (Option+Space):
        brew install --cask shunya1810/koe/koe-asr
    EOS
  end

  test do
    output = shell_output("#{bin}/koe-asr doctor")
    assert_match "Apple", output
  end
end
