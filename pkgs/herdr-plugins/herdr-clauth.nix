{
  lib,
  mkHerdrPlugin,
  fetchFromGitHub,
  rustPlatform,
  coreutils,
  gnugrep,
  gnused,
}: let
  version = "0.20.1";

  src = fetchFromGitHub {
    owner = "uwuclxdy";
    repo = "clauth";
    rev = "v${version}";
    hash = "sha256-wXhYJt428hLM73LVTMfUxMXqzjl9yvqYywYm49JTCEI=";
  };

  clauth = rustPlatform.buildRustPackage {
    pname = "clauth";
    inherit version src;
    cargoHash = "sha256-B+Zyepz4GayxComLarDQThuO/ZyJu0MFQxJXV8bR48E=";

    # Dozens of the oauth and scheduler tests stall for minutes each in the
    # sandbox; the suite didn't finish within half an hour.
    doCheck = false;

    meta.mainProgram = "clauth";
  };
in
  mkHerdrPlugin {
    pname = "herdr-clauth";
    inherit version src;
    pluginRoot = "herdr-plugin";

    # The dashboard pane runs a bare `clauth`, and the scripts call it too.
    wrapCommands = ["clauth" "sh"];
    runtimeInputs = [clauth coreutils gnugrep gnused];

    postInstall = ''
      cp ${src}/LICENSE $out/
    '';

    passthru = {inherit clauth;};

    meta = {
      homepage = "https://github.com/uwuclxdy/clauth";
      license = lib.licenses.mit;
    };
  }
