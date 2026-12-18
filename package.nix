{
  lib,
  stdenv,
  fetchurl,
}:

let
  data = builtins.fromJSON (builtins.readFile ./version.json);
  system = stdenv.hostPlatform.system;

  asset =
    {
      x86_64-linux = "gurk-linux-x86_64";
    }
    .${system} or (throw "gurk: unsupported system ${system}");
in
stdenv.mkDerivation {
  pname = "gurk";
  version = data.version;

  src = fetchurl {
    url = "https://github.com/atomic-235/gurk-flake/releases/download/v${data.version}/${asset}";
    hash = data.assets.${system};
  };

  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/gurk"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Signal Messenger client for terminal with vim-like modal keybindings (static release binary)";
    homepage = "https://github.com/boxdot/gurk-rs";
    license = licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "gurk";
  };
}
