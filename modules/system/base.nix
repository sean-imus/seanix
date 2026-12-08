{
  flake.modules.nixos.common =
    { pkgs, ... }:
    {
      boot = {
        loader = {
          systemd-boot = {
            enable = true;
            configurationLimit = 5;
            editor = false;
          };
          efi.canTouchEfiVariables = true;
          timeout = 0;
        };

        tmp.cleanOnBoot = true;
        supportedFilesystems = [ "ntfs" ];
        bcache.enable = false;

        kernel.sysctl = {
          "vm.page-cluster" = 0;
          "vm.swappiness" = 180;
        };
      };

      zramSwap.enable = true;

      networking = {
        networkmanager.enable = true;
        modemmanager.enable = false;
      };
      users.users.sean.extraGroups = [ "networkmanager" ];

      services = {
        udev.packages = [ pkgs.libmtp.out ];
        fwupd.enable = true;
        speechd.enable = false;
        gnome.gnome-keyring.enable = false;
      };

      environment.defaultPackages = [ ];
      programs.nano.enable = false;
      documentation = {
        doc.enable = false;
        info.enable = false;
        nixos.enable = false;
      };
    };
}
