{
  flake.modules.nixos.common =
    { lib, pkgs, ... }:
    {
      security.wrappers.btop = {
        owner = "root";
        group = "root";
        capabilities = "cap_perfmon+ep";
        source = lib.getExe pkgs.btop;
      };
    };

  flake.modules.homeManager.common.programs.btop = {
    enable = true;
    package = null;
    settings = {
      update_ms = 1000;
      color_theme = "everforest-dark-medium";
    };
  };
}
