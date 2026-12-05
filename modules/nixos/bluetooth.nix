# Bluetooth, managed with bluetui on Mod+Ctrl+B.
{ pkgs, ... }:
let
  inherit (import ../lib/niri-binds.nix) floatingTerminal;
in
{
  hardware.bluetooth.enable = true;

  environment.systemPackages = [ pkgs.bluetui ];

  # Pairing and connecting in a floating terminal
  home-manager.sharedModules = [
    { wayland.windowManager.niri.settings = floatingTerminal "Mod+Ctrl+B" "bluetui" [ "bluetui" ]; }
  ];
}
