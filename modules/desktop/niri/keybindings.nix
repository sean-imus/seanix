{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      workspaceBinds = lib.mergeAttrsList (
        map (n: {
          "Mod+${toString n}".focus-workspace = n;
          "Mod+Ctrl+${toString n}".move-column-to-workspace = n;
        }) (lib.range 1 9)
      );
    in
    {
      wayland.windowManager.niri.settings = {
        recent-windows.binds = {
          "Mod+Tab".next-window = { };
          "Mod+Shift+Tab".previous-window = { };
        };

        binds = workspaceBinds // {
          "XF86MonBrightnessUp" = {
            _props.allow-when-locked = true;
            spawn = [
              (lib.getExe pkgs.brightnessctl)
              "set"
              "10%+"
            ];
          };
          "XF86MonBrightnessDown" = {
            _props.allow-when-locked = true;
            spawn = [
              (lib.getExe pkgs.brightnessctl)
              "-n"
              "set"
              "10%-"
            ];
          };

          "Mod+O" = {
            _props.repeat = false;
            _props.allow-inhibiting = false;
            toggle-overview = { };
          };
          "Mod+Q" = {
            _props.repeat = false;
            close-window = { };
          };

          "Mod+H".focus-column-left = { };
          "Mod+J".focus-window-or-workspace-down = { };
          "Mod+K".focus-window-or-workspace-up = { };
          "Mod+L".focus-column-right = { };

          "Mod+Shift+H".move-column-left = { };
          "Mod+Shift+J".move-window-down-or-to-workspace-down = { };
          "Mod+Shift+K".move-window-up-or-to-workspace-up = { };
          "Mod+Shift+L".move-column-right = { };

          "Mod+Ctrl+H".focus-monitor-left = { };
          "Mod+Ctrl+J".focus-monitor-down = { };
          "Mod+Ctrl+K".focus-monitor-up = { };
          "Mod+Ctrl+L".focus-monitor-right = { };

          "Mod+Shift+Ctrl+H".move-column-to-monitor-left = { };
          "Mod+Shift+Ctrl+J".move-column-to-monitor-down = { };
          "Mod+Shift+Ctrl+K".move-column-to-monitor-up = { };
          "Mod+Shift+Ctrl+L".move-column-to-monitor-right = { };

          "Mod+WheelScrollDown" = {
            _props.cooldown-ms = 150;
            focus-workspace-down = { };
          };
          "Mod+WheelScrollUp" = {
            _props.cooldown-ms = 150;
            focus-workspace-up = { };
          };
          "Mod+WheelScrollRight".focus-column-right = { };
          "Mod+WheelScrollLeft".focus-column-left = { };
          "Mod+Shift+WheelScrollDown".focus-column-left = { };
          "Mod+Shift+WheelScrollUp".focus-column-right = { };

          "Mod+Comma".consume-or-expel-window-left = { };
          "Mod+Period".consume-or-expel-window-right = { };

          "Mod+F".maximize-column = { };
          "Mod+Shift+F".fullscreen-window = { };
          "Mod+Ctrl+F".maximize-window-to-edges = { };
          "Mod+Shift+0".expand-column-to-available-width = { };

          "Mod+Minus".set-column-width = "-10%";
          "Mod+Plus".set-column-width = "+10%";
          "Mod+Shift+Minus".set-window-height = "-10%";
          "Mod+Shift+Plus".set-window-height = "+10%";

          "Mod+V".toggle-window-floating = { };
          "Mod+Shift+V".switch-focus-between-floating-and-tiling = { };

          "Mod+NumberSign".show-hotkey-overlay = { };

          "Mod+Escape" = {
            _props.allow-inhibiting = false;
            toggle-keyboard-shortcuts-inhibit = { };
          };

          "Mod+Shift+E".quit = { };

          "Mod+Space".spawn = "fuzzel";
          "Mod+T".spawn = "foot";
          "Mod+B".spawn = "chromium-privat";
        };
      };
    };
}
