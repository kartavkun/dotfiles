{
  fetchFromGitHub,
  lua,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "sbarlua";
  version = "unstable-dba9cc4";

  src = fetchFromGitHub {
    owner = "FelixKratz";
    repo = "SbarLua";
    rev = "dba9cc421b868c918d5c23c408544a28aadf2f2f";
    hash = "sha256-lhLTrdufA3ALJ2S5HLdgNOr5seWIWEHkVhZNPObzbvI=";
  };

  buildInputs = [ lua ];

  buildPhase = ''
    runHook preBuild
    "$CC" -std=c99 -O3 -bundle -undefined dynamic_lookup \
      -framework CoreFoundation src/*.c -o sketchybar.so
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 sketchybar.so "$out/lib/lua/${lua.luaversion}/sketchybar.so"
    runHook postInstall
  '';
}
