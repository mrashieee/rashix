{ lib, stdenvNoCC, fetchurl }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "backlog-md";
  version = "2.1.1";

  src = fetchurl {
    url = "https://github.com/MrLesk/Backlog.md/releases/download/v${finalAttrs.version}/backlog-bun-linux-x64";
    hash = "sha256-kf+Azebs8WQbX5E4PECmSf7UbkpWmGEGMuLmK+/dS0Q=";
  };

  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/backlog"
    runHook postInstall
  '';

  meta = {
    description = "Markdown-based task management CLI for humans and AI agents";
    homepage = "https://backlog.md";
    license = lib.licenses.mit;
    mainProgram = "backlog";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
