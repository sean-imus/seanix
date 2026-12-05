{
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  services.getty = {
    autologinUser = "sean";
    autologinOnce = true;
  };

  home-manager.sharedModules = [
    {
      programs.fish.interactiveShellInit = ''
        if test -z "$DISPLAY"; and test -z "$WAYLAND_DISPLAY"; and test (tty) = "/dev/tty1"
          exec niri-session
        end
      '';
    }
  ];
}
