{
  lib,
  callPackage,
  mkHerdrPlugin,
  fetchFromGitHub,
}: let
  version = "0.19.0";

  src = fetchFromGitHub {
    owner = "zenbu-labs";
    repo = "terminal-browser";
    rev = "v${version}";
    hash = "sha256-RBMQCo9hG7rdXdw9byTPr/wPo9E+FQ0Q4U/Ype5IaWE=";
  };

  # What the manifest's [[build]] hook installs into ~/.local/share.
  terminal-browser-bin = callPackage ./prebuilt-release.nix {} {
    pname = "terminal-browser";
    electron = true;
    inherit version;
    url = target: "https://terminal-browser.sh/install/dl/stable/v${version}/terminal-browser-${target}.tar.gz";
    releaseHashes = {
      x86_64-linux = "sha256-kkRmG3kFxS3x1Up7HoZHsxasgeMXPIspcbZXl3LR2ns=";
      aarch64-linux = "sha256-N4jRXAyAydsl4KzEUyp/JQsMaSB5qMmqpRfEvy0tZE8=";
      x86_64-darwin = "sha256-6PwNGgvt/Sa6TZYmfqsMk731Q2pzgDvpRVGvG/93bB4=";
      aarch64-darwin = "sha256-6kibtkqhuQ7b4ysmPo9+zJ2g4P2jjiAKp+/bPENrbjQ=";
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
