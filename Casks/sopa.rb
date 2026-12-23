cask "sopa" do
  version "0.3.2"
  sha256 "e64f09cb43ce89f372bbdee7ad2a5bc6d01dfb09a32f6fd14460121cc7cf1b47"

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
  end

  uninstall signal:     ["TERM", "co.strangepixels.dictado"],
            on_upgrade: :signal

  zap trash: "~/Library/Application Support/Dictado"

  caveats <<~EOS
    Abre Sopa desde Aplicaciones. La primera vez, dale permiso de Micrófono y de Accesibilidad.
    Sopa dicta con la tecla Fn: al abrirla, deja la acción de Fn de macOS en «No hacer nada».
  EOS
end
