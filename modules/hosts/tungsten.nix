{ config, ... }:
{
  configurations.nixos.tungsten.module = {
    imports = with config.flake.modules.nixos; [
      desktop
      hardware-dev
      logitech
      virtualisation
    ];

    nixpkgs.hostPlatform = "x86_64-linux";

    hardware.enableRedistributableFirmware = true;

    disko.devices.disk.main.device = "/dev/disk/by-id/PLACEHOLDER";

    services.tailscale.extraUpFlags = [ "--advertise-tags=tag:desktop" ];

    system.stateVersion = "26.11";
  };
}
