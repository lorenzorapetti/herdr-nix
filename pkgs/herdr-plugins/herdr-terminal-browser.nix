{
  lib,
  callPackage,
  mkHerdrPlugin,
  fetchFromGitHub,
}: let
  version = "0.20.1";

  src = fetchFromGitHub {
    owner = "zenbu-labs";
    repo = "terminal-browser";
    rev = "v${version}";
    hash = "sha256-YHyCMJc3d4w9+9kUPtfhKXpbwi4Nytpi45ArlRCt/c0=";
  };

  # What the manifest's [[build]] hook installs into ~/.local/share.
  terminal-browser-bin = callPackage ./prebuilt-release.nix {} {
    pname = "terminal-browser";
    electron = true;
    inherit version;
    url = target: "https://terminal-browser.sh/install/dl/stable/v${version}/terminal-browser-${target}.tar.gz";
    releaseHashes = {
      x86_64-linux = "sha256-4MX9yjzK5/PucLzwSydS9Ruyg73xgHq68gKhM9BdoZM=";
      aarch64-linux = "sha256-eyAv1E3RkpmHkvxO4dax6xIJ7AZ/HVjComRsiSDndws=";
      x86_64-darwin = "sha256-+ZcSz+F0aJSbaXfdgGIScigyM73DwcJGt1m4BZYHadI=";
      aarch64-darwin = "sha256-1OTszbzcY40FK/EnBINrGOEJwPeDryJuioVXoGTuRB4=";
    };

    # The launcher follows symlinks to find its install root.
    postInstall = ''
      mkdir -p $out/bin
      ln -s $out/lib/terminal-browser/bin/terminal-browser $out/bin/terminal-browser
    '';

    meta = {
      homepage = "https://github.com/zenbu-labs/terminal-browser";
      license = lib.licenses.mit;
      mainProgram = "terminal-browser";
    };
  };
in
  mkHerdrPlugin {
    pname = "herdr-terminal-browser";
    inherit version src;
    pluginRoot = "herdr-plugin";

    runtimeInputs = [terminal-browser-bin];

    postInstall = ''
      cp ${src}/LICENSE $out/
    '';

    passthru = {
      inherit terminal-browser-bin;
      inherit (terminal-browser-bin) releases;
    };

    meta = {
      homepage = "https://github.com/zenbu-labs/terminal-browser";
      changelog = "https://github.com/zenbu-labs/terminal-browser/releases/tag/v${version}";
      license = lib.licenses.mit;
      inherit (terminal-browser-bin.meta) platforms;
    };
  }
