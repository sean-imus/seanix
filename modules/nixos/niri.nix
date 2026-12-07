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
      services.polkit-gnome.enable = true;

      programs.fish.interactiveShellInit = ''
        if test -z "$DISPLAY"; and test -z "$WAYLAND_DISPLAY"; and test (tty) = "/dev/tty1"
          exec niri-session
        end
      '';
    }
  ];
}
