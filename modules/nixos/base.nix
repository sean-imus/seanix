# General system preferences that aren't tied to this hardware or one feature:
# boot loader, networking, compressed swap in RAM and a lean default install.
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

    # Tuned for compressed swap in RAM: swap eagerly, read one page at a time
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
  # Lets sean change networks without sudo
  users.users.sean.extraGroups = [ "networkmanager" ];

  # Firmware updates for devices that support it (fwupdmgr)
  services.fwupd.enable = true;

  # Nothing installed or running that isn't asked for elsewhere
  environment.defaultPackages = [ ];
  programs.nano.enable = false;
  services.speechd.enable = false;
  documentation = {
    doc.enable = false;
    info.enable = false;
    nixos.enable = false;
  };
}
