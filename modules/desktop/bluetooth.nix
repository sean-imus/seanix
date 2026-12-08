{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      hardware.bluetooth.enable = true;

      environment.systemPackages = [ pkgs.bluetui ];
    };

  flake.modules.homeManager.desktop.wayland.windowManager.niri.settings.binds."Mod+Ctrl+B".spawn = [
    "foot"
    "bluetui"
  ];
}
