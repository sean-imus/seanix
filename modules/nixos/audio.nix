{ pkgs, ... }:
let
  inherit (import ../lib/niri-binds.nix) locked floatingTerminal;
in
{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  security.rtkit.enable = true;

  environment.systemPackages = [
    pkgs.playerctl
    pkgs.wiremix
  ];

  home-manager.sharedModules = [
    {
      services.playerctld.enable = true;

      wayland.windowManager.niri.settings = {
        binds = {
          "XF86AudioRaiseVolume" = locked {
            spawn-sh = "swayosd-client --output-volume +10 --max-volume 100";
          };
          "XF86AudioLowerVolume" = locked { spawn-sh = "swayosd-client --output-volume -10"; };
          "XF86AudioMute" = locked { spawn-sh = "swayosd-client --output-volume mute-toggle"; };
          "XF86AudioMicMute" = locked { spawn-sh = "swayosd-client --input-volume mute-toggle"; };
          "XF86AudioPlay" = locked { spawn-sh = "playerctl play-pause"; };
          "XF86AudioStop" = locked { spawn-sh = "playerctl stop"; };
          "XF86AudioPrev" = locked { spawn-sh = "playerctl previous"; };
          "XF86AudioNext" = locked { spawn-sh = "playerctl next"; };
        };
      };
    }

    {
      wayland.windowManager.niri.settings = floatingTerminal "Mod+Ctrl+A" "wiremix" [
        "wiremix"
        "-v"
        "playback"
      ];
    }
  ];
}
