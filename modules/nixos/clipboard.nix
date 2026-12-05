{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.wl-clipboard
    pkgs.cliphist
  ];

  home-manager.sharedModules = [
    {
      wayland.windowManager.niri.settings = {
        _children = [
          {
            spawn-at-startup._args = [
              "wl-paste"
              "--watch"
              "cliphist"
              "store"
            ];
          }
          {
            spawn-at-startup._args = [
              "wl-paste"
              "--type"
              "image/png"
              "--watch"
              "cliphist"
              "store"
            ];
          }
        ];

        binds."Mod+Ctrl+Y".spawn-sh =
          "cliphist list | fuzzel --dmenu --with-nth 2 | cliphist decode | wl-copy";
      };
    }
  ];
}
