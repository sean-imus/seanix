{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.wl-clipboard ];

  home-manager.sharedModules = [
    {
      services.cliphist.enable = true;
      wayland.windowManager.niri.settings.binds."Mod+Ctrl+Y".spawn-sh =
        "cliphist list | fuzzel --dmenu --with-nth 2 | cliphist decode | wl-copy";
    }
  ];
}
