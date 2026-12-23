cask "sopa" do
  version "0.2.0"
  sha256 "20f92b5c7f749c6be21ab2462315f886314cc3b30c6de90f838fdea3d8fdb7b3"

  url "https://github.com/thestrangepixels/homebrew-tap/releases/download/sopa-#{version}/Sopa.zip"
  name "Sopa"
  desc "Local dictation that types what you say at the cursor"
  homepage "https://sopa-sand.vercel.app/"

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Sopa.app"
  binary "#{appdir}/Sopa.app/Contents/MacOS/sopa"

  postflight_steps do
    # La app no tiene certificado de Apple; con la marca de descarga, macOS no la deja abrir.
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Sopa.app"]

    # El modelo de voz, 740 MB. Solo la primera vez.
    mkdir_p "Library/Application Support/Dictado/models", base: :home
    unless_path_exists "Library/Application Support/Dictado/models/parakeet-ultra-Q8_0.gguf", base: :home do
      run "/usr/bin/curl",
          args:           [
            "--fail", "--location", "--progress-bar", "--output", "{{temp}}/sopa-modelo.gguf",
            "https://huggingface.co/handy-computer/parakeet-ultra-gguf/resolve/a1539be1b849ea7463b88343e5277b373d0c4ea9/parakeet-ultra-Q8_0.gguf"
          ],
          network_access: true
      move "{{temp}}/sopa-modelo.gguf",
           "Library/Application Support/Dictado/models/parakeet-ultra-Q8_0.gguf",
           target_base: :home
    end

    run "/usr/bin/open", args: ["-g", "{{appdir}}/Sopa.app"], must_succeed: false
  end

  uninstall signal: ["TERM", "co.strangepixels.dictado"]

  zap trash: "~/Library/Application Support/Dictado"

  caveats <<~EOS
    Sopa ya está abierta en la barra de menús. Dale permiso de Micrófono y de Accesibilidad.
  EOS
end
