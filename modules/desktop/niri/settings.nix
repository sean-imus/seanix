{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    let
      green = "#a7c080";

      spawnAtStartup = command: { spawn-at-startup._args = command; };
    in
    {
      wayland.windowManager.niri.settings = {
        _children = [
          (spawnAtStartup [
            "${pkgs.swaybg}/bin/swaybg"
            "-i"
            "${../../../assets/everforest.png}"
            "-m"
            "fill"
          ])
          {
            window-rule = {
              match._props.app-id = "^libreoffice-";
              open-maximized-to-edges = false;
            };
          }
        ];

        input = {
          keyboard.numlock = true;
          touchpad = {
            tap = { };
            natural-scroll = { };
            dwt = { };
            drag-lock = { };
          };
          warp-mouse-to-focus = { };
          focus-follows-mouse._props = {
            max-scroll-amount = "0%";
          };
        };

        cursor.hide-when-typing = true;

        layout = {
          gaps = 2;
          background-color = "#000000";
          always-center-single-column = { };
          default-column-width.proportion = 0.5;
          focus-ring = {
            width = 2;
            active-color = green;
            inactive-color = "#00000000";
          };
        };

        hotkey-overlay.skip-at-startup = { };

        prefer-no-csd = { };

        clipboard.disable-primary = { };
      };
    };
}
