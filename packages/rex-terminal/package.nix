{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rex-terminal";
  version = "1.0.2-2522";

  src = fetchurl {
    url = "https://blob.superlogical.com/public/rex-app/stable-arm64/Rex-${finalAttrs.version}.dmg";
    hash = "sha256-zwgoOQORv2MeWzYkrB+Oejk2p0EWSqjVutqROpzsNtQ=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [ undmg ];
  sourceRoot = "Rex.app";

  # Leave the bundle untouched to keep its signature valid
  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/Rex.app"
    cp -R . "$out/Applications/Rex.app"

    runHook postInstall
  '';

  meta = {
    description = "Terminal and multiplexer built on libghostty";
    homepage = "https://www.superlogical.com/rex";
    changelog = "https://www.superlogical.com/rex/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
  };
})
