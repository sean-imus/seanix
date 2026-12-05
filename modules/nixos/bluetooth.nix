{ pkgs, ... }:
let
  inherit (import ../lib/niri-binds.nix) floatingTerminal;
in
{
  hardware.bluetooth.enable = true;

  environment.systemPackages = [ pkgs.bluetui ];

  home-manager.sharedModules = [
    { wayland.windowManager.niri.settings = floatingTerminal "Mod+Ctrl+B" "bluetui" [ "bluetui" ]; }
  ];
}
