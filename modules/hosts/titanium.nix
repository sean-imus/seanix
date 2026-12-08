{ config, ... }:
{
  configurations.nixos.titanium.module =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        desktop
        hardware-dev
        laptop
        logitech
        rdp-work
        virtualisation
        wifi
      ];

      nixpkgs.hostPlatform = "x86_64-linux";

      hardware = {
        enableRedistributableFirmware = true;
        cpu.intel.updateMicrocode = true;
        graphics.extraPackages = [ pkgs.intel-media-driver ];
      };

      boot.initrd.availableKernelModules = [ "thunderbolt" ];

      disko.devices.disk.main.device = "/dev/disk/by-id/nvme-SAMSUNG_MZALQ512HALU-000L2_S4UKNF0R457642";

      swapDevices = [
        {
          device = "/swapfile";
          size = 24 * 1024;
        }
      ];

      services.tailscale.extraUpFlags = [ "--advertise-tags=tag:notebook" ];

      system.stateVersion = "26.11";
    };
}
