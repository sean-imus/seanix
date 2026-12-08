{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.desktop = {
    programs.niri = {
      enable = true;
      useNautilus = false;
    };

    services.getty = {
      autologinUser = "sean";
      autologinOnce = true;
    };

    home-manager.sharedModules = [ homeManager.desktop ];
  };

  flake.modules.homeManager.desktop = {
    wayland.windowManager.niri = {
      enable = true;
      portalPackage = null;
      systemd.enable = false;
    };

    services.polkit-gnome.enable = true;

    programs.fish.interactiveShellInit = ''
      if test -z "$DISPLAY"; and test -z "$WAYLAND_DISPLAY"; and test (tty) = "/dev/tty1"
        exec niri-session
      end
    '';
  };
}
