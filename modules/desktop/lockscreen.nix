{
  flake.modules.homeManager.desktop =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      bg0 = "2d353b";
      bg1 = "343f44";
      fg = "d3c6aa";
      red = "e67e80";
      green = "a7c080";
      aqua = "83c092";

      lock = "${pkgs.swaylock}/bin/swaylock -f";
      niri = lib.getExe osConfig.programs.niri.package;
    in
    {
      programs.swaylock = {
        enable = true;
        settings = {
          color = bg0;
          inside-color = bg1;
          ring-color = green;
          key-hl-color = aqua;
          bs-hl-color = red;
          text-color = fg;
        };
      };

      services.swayidle = {
        enable = true;
        events = {
          inherit lock;
          before-sleep = lock;
        };
        timeouts = [
          {
            timeout = 300;
            command = lock;
          }
          {
            timeout = 600;
            command = "${niri} msg action power-off-monitors";
            resumeCommand = "${niri} msg action power-on-monitors";
          }
        ];
      };

      wayland.windowManager.niri.settings.binds."Super+Alt+L".spawn-sh = "loginctl lock-session";
    };
}
