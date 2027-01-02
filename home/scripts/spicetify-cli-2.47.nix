# Local prebuilt Spicetify CLI 2.47.0. Newer than nixpkgs 2.46.7,
# whose wrapper can stall on reload and leave the adblock extension inactive.
{ pkgs }:
pkgs.stdenvNoCC.mkDerivation rec {
  pname = "spicetify-cli";
  version = "2.47.0";

  src = pkgs.fetchurl {
    url = "https://github.com/spicetify/cli/releases/download/v${version}/spicetify-${version}-linux-amd64.tar.gz";
    hash = "sha256-FlEgaKo5kOCfnuwwI0BmYbmq2JxP14H8s9NSunIt99Q=";
  };

  dontStrip = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack
    tar -xzf "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/spicetify" "$out/bin"
    cp -r . "$out/share/spicetify"
    chmod +x "$out/share/spicetify/spicetify"
    ln -s "$out/share/spicetify/spicetify" "$out/bin/spicetify"
    runHook postInstall
  '';

  meta = {
    description = "Command-line tool to customize Spotify client";
    homepage = "https://github.com/spicetify/cli";
    license = pkgs.lib.licenses.gpl3Plus;
    mainProgram = "spicetify";
  };
}
