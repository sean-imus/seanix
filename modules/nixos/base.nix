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

    supportedFilesystems = [ "ntfs" ];
    tmp.cleanOnBoot = true;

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

  services.fwupd.enable = true;

  environment.defaultPackages = [ ];
  programs.nano.enable = false;
  services.speechd.enable = false;
  documentation = {
    doc.enable = false;
    info.enable = false;
    nixos.enable = false;
  };
}
