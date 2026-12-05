{ lib, pkgs, ... }:
let
  floatingTerminal = import ../lib/floating-terminal.nix;

  mediaKeys = {
    XF86AudioRaiseVolume = "swayosd-client --output-volume +5 --max-volume 100";
    XF86AudioLowerVolume = "swayosd-client --output-volume -5";
    XF86AudioMute = "swayosd-client --output-volume mute-toggle";
    XF86AudioMicMute = "swayosd-client --input-volume mute-toggle";
    XF86AudioPlay = "playerctl play-pause";
    XF86AudioPrev = "playerctl previous";
    XF86AudioNext = "playerctl next";
  };
in
{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  security.rtkit.enable = true;

  environment.systemPackages = [ pkgs.wiremix ];

  home-manager.sharedModules = [
    {
      services.playerctld.enable = true;

      wayland.windowManager.niri.settings.binds = lib.mapAttrs (_: spawn-sh: {
        _props.allow-when-locked = true;
        inherit spawn-sh;
      }) mediaKeys;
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
