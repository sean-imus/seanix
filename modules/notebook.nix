{ pkgs, ... }:
{
  imports = [
    ./nixos/audio.nix
    ./nixos/base.nix
    ./nixos/bluetooth.nix
    ./nixos/browser.nix
    ./nixos/btop.nix
    ./nixos/capture.nix
    ./nixos/claude-code.nix
    ./nixos/clipboard.nix
    ./nixos/disk.nix
    ./nixos/dropbox.nix
    ./nixos/hardware-dev.nix
    ./nixos/locale.nix
    ./nixos/lockscreen.nix
    ./nixos/logitech.nix
    ./nixos/niri.nix
    ./nixos/nix.nix
    ./nixos/power.nix
    ./nixos/printing.nix
    ./nixos/rdp-work.nix
    ./nixos/secrets.nix
    ./nixos/tailscale.nix
    ./nixos/virtualisation.nix
    ./nixos/wifi.nix

    ./sean.nix
  ];

  networking.hostName = "notebook";
  nixpkgs.hostPlatform = "x86_64-linux";

  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    graphics.extraPackages = [ pkgs.intel-media-driver ];
  };

  boot.initrd.availableKernelModules = [ "thunderbolt" ];

  system.stateVersion = "26.11";
}
