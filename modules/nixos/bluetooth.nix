{ pkgs, ... }:
{
  hardware.bluetooth.enable = true;

  environment.systemPackages = [ pkgs.bluetui ];

  home-manager.sharedModules = [
    {
      wayland.windowManager.niri.settings.binds."Mod+Ctrl+B".spawn = [
        "foot"
        "bluetui"
      ];
    }
  ];
}
