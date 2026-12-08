{
  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      grey0 = "#7a8478";
      fg = "#d3c6aa";
      red = "#e67e80";
      yellow = "#dbbc7f";
      green = "#a7c080";

      brightnessctl = lib.getExe pkgs.brightnessctl;
    in
    {
      programs.waybar = {
        enable = true;
        systemd.enable = true;
        settings.main = {
          layer = "top";
          position = "bottom";
          height = 16;
          spacing = 6;
          modules-left = [ "clock" ];
          modules-right = [
            "power-profiles-daemon"
            "backlight"
            "pulseaudio#source"
            "pulseaudio"
            "battery"
          ];
          clock = {
            format = "{:%H:%M %d.%m.%Y}";
            tooltip = false;
          };
          power-profiles-daemon = {
            format = "PERF {icon}";
            format-icons = {
              performance = "high";
              balanced = "mid";
              power-saver = "low";
            };
            tooltip = false;
          };
          backlight = {
            format = "BRI {percent}%";
            on-scroll-up = "${brightnessctl} set 10%+";
            on-scroll-down = "${brightnessctl} -n set 10%-";
            tooltip = false;
          };
          "pulseaudio#source" = {
            format = "{format_source}";
            format-source = "MIC {volume}%";
            format-source-muted = "MIC muted";
            target = "source";
            scroll-step = 5;
            on-click = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
            tooltip = false;
          };
          pulseaudio = {
            format = "VOL {volume}%";
            format-muted = "VOL muted";
            scroll-step = 5;
            on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            tooltip = false;
          };
          battery = {
            format = "BAT {capacity}%";
            states.critical = 15;
            tooltip = false;
          };
        };
        style = ''
          * {
            font-family: monospace;
            font-size: 11px;
            min-height: 0;
            padding: 0;
            margin: 0;
            border: none;
            border-radius: 0;
          }
          window#waybar {
            background: transparent;
            color: ${fg};
          }
          .modules-left { margin-left: 6px; }
          .modules-right { margin-right: 6px; }
          #power-profiles-daemon.performance { color: ${red}; }
          #power-profiles-daemon.balanced { color: ${yellow}; }
          #power-profiles-daemon.power-saver { color: ${green}; }
          #pulseaudio:not(.source).muted, #pulseaudio.source.source-muted { color: ${grey0}; }
          #battery.charging, #battery.full { color: ${green}; }
          #battery.critical:not(.charging) { color: ${red}; }
        '';
      };
    };
}
