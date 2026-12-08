{
  configurations.nixos.neon.module = {
    nixpkgs.hostPlatform = "x86_64-linux";

    hardware.enableRedistributableFirmware = true;

    disko.devices.disk.main.device = "/dev/disk/by-id/PLACEHOLDER";

    services.tailscale.extraUpFlags = [ "--advertise-tags=tag:server" ];

    system.stateVersion = "26.11";
  };
}
