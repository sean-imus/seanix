{ pkgs, ... }:
let
  floatingTerminal = import ../lib/floating-terminal.nix;
in
{
  hardware.bluetooth.enable = true;

  environment.systemPackages = [ pkgs.bluetui ];

  home-manager.sharedModules = [
    { wayland.windowManager.niri.settings = floatingTerminal "Mod+Ctrl+B" "bluetui" [ "bluetui" ]; }
  ];
}
