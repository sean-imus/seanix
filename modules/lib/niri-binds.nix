# Helpers for niri keybindings, imported where used.
#
#   inherit (import ../lib/niri-binds.nix) locked floatingTerminal;
{
  # Marks a bind as working on the lock screen too (media and brightness keys).
  #   "XF86AudioPlay" = locked { spawn-sh = "playerctl play-pause"; };
  locked = bind: { _props.allow-when-locked = true; } // bind;

  # niri settings that open a terminal app in a floating foot window on a key.
  # The app id doubles as the window rule match.
  #   wayland.windowManager.niri.settings = floatingTerminal "Mod+Ctrl+B" "bluetui" [ "bluetui" ];
  floatingTerminal = key: appId: command: {
    binds.${key}.spawn = [
      "foot"
      "--app-id"
      appId
    ]
    ++ command;

    _children = [
      {
        window-rule._children = [
          {
            match._props.app-id = "^${appId}$";
            open-floating = true;
          }
        ];
      }
    ];
  };
}
