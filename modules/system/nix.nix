{
  flake.modules.nixos.common = {
    nix = {
      channel.enable = false;
      settings = {
        download-buffer-size = 134217728;
        warn-dirty = false;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
    };

    programs.nh = {
      enable = true;
      flake = "/home/sean/seanix";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep 5 --optimise";
      };
    };
  };
}
