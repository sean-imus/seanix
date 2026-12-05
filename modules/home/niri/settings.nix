# niri behaviour: layout, input devices and wallpaper.
{ pkgs, ... }:
let
  # Everforest Dark
  green = "#a7c080";

  presets._children = map (proportion: { inherit proportion; }) [
    0.25
    0.33333
    0.5
    0.66667
    0.75
  ];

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
      gaps = 6;
      background-color = "#000000";
      center-focused-column = "on-overflow";
      always-center-single-column = { };
      preset-column-widths = presets;
      preset-window-heights = presets;
      focus-ring = {
        width = 2;
        active-color = green;
        inactive-color = "#00000000";
      };
    };

    hotkey-overlay.skip-at-startup = { };

    prefer-no-csd = { };

    screenshot-path = "~/Screenshots/%Y-%m-%d %H-%M-%S.png";

    clipboard.disable-primary = { };
  };
}
