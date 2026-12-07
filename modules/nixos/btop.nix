{ lib, pkgs, ... }:
{
  security.wrappers.btop = {
    owner = "root";
    group = "root";
    capabilities = "cap_perfmon+ep";
    source = lib.getExe pkgs.btop;
  };

  home-manager.sharedModules = [
    {
      programs.btop = {
        enable = true;
        package = null;
        settings = {
          update_ms = 1000;
          color_theme = "everforest-dark-medium";
        };
      };
    }
  ];
}
