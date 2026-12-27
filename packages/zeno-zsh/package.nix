{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  deno,
  sqlite,
}:

let
  version = "0.4.1-unstable-2026-12-26";
  sqliteLib = "${lib.getLib sqlite}/lib/libsqlite3.dylib";

  src = fetchFromGitHub {
    owner = "yuki-yano";
    repo = "zeno.zsh";
    rev = "527eb2e890c5e45f5045a3a15267a55616fb21fe";
    hash = "sha256-TzC4V44nxL1MRiFq55+bvqePBiDPAndAxhnLPTCOblU=";
  };

  # Fetch dependencies at build time using our own lockfile
  deps = stdenvNoCC.mkDerivation {
    pname = "zeno-zsh-deps";
    inherit version src;

    nativeBuildInputs = [ deno ];

    buildPhase = ''
      # Use a temporary home and Deno cache
      export HOME=$TMPDIR
      export DENO_DIR=$TMPDIR/deno
      export DENO_NO_UPDATE_CHECK=1

      deno cache --vendor --node-modules-dir=auto --no-check \
        --lock=${./deno.lock} --frozen src/cli.ts src/server.ts
    '';

    installPhase = ''
      mkdir $out
      cp -R vendor node_modules $out/
    '';

    dontFixup = true;
    outputHashMode = "recursive";
    outputHash = "sha256-eE3nwR07sfTdUVy30X7ZXUtkiwXFKw4CTmEKm9EfZZo=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "zeno-zsh";
  inherit version src;

  # Use bundled dependencies instead of downloading them at runtime
  postPatch = ''
    substituteInPlace bin/zeno{,-server} shells/zsh/functions/zeno{,-server} \
      --replace-fail "--node-modules-dir=auto" "--node-modules-dir=manual --vendor --cached-only"
    substituteInPlace bin/zeno{,-server} \
      --replace-fail "exec deno run" "DENO_SQLITE_PATH=${sqliteLib} exec ${lib.getExe deno} run"
    substituteInPlace shells/zsh/functions/zeno{,-server} \
      --replace-fail "command deno run" "DENO_SQLITE_PATH=${sqliteLib} command ${lib.getExe deno} run"
  '';

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/zeno-zsh
    cp -R bin shells src deno.json *.zsh $out/share/zeno-zsh/
    cp -R ${deps}/. $out/share/zeno-zsh/

    runHook postInstall
  '';

  meta = {
    description = "Zsh fuzzy completion, snippets and history selection powered by Deno";
    homepage = "https://github.com/yuki-yano/zeno.zsh";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
  };
}
