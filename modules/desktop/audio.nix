{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      services.pipewire = {
        enable = true;
        pulse.enable = true;
        alsa.enable = true;
      };

      security.rtkit.enable = true;

      environment.systemPackages = [ pkgs.wiremix ];
    };

  flake.modules.homeManager.desktop =
    { lib, ... }:
    let
      mediaKeys = {
        XF86AudioRaiseVolume = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
        XF86AudioLowerVolume = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        XF86AudioMute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        XF86AudioMicMute = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        XF86AudioPlay = "playerctl play-pause";
        XF86AudioPrev = "playerctl previous";
        XF86AudioNext = "playerctl next";
      };
    in
    {
      services.playerctld.enable = true;

      wayland.windowManager.niri.settings.binds =
        lib.mapAttrs (_: spawn-sh: {
          _props.allow-when-locked = true;
          inherit spawn-sh;
        }) mediaKeys
        // {
          "Mod+Ctrl+A".spawn = [
            "foot"
            "wiremix"
            "-v"
            "playback"
          ];
        };
    };
}
