# The notebook host: what this machine is, its hardware, and the list of
# everything it runs. Each feature lives in its own module under nixos/;
# the user is in sean.nix.
{ pkgs, ... }:
{
  imports = [
    ./nixos/audio.nix
    ./nixos/base.nix
    ./nixos/bluetooth.nix
    ./nixos/claude-code.nix
    ./nixos/claude-sudo.nix
    ./nixos/clipboard.nix
    ./nixos/disk.nix
    ./nixos/dropbox.nix
    ./nixos/fonts.nix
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
    ./nixos/virtualisation.nix
    ./nixos/wifi.nix
    ./sean.nix
  ];

  networking.hostName = "notebook";
  nixpkgs.hostPlatform = "x86_64-linux";

  # Intel CPU and GPU
  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    graphics.extraPackages = [ pkgs.intel-media-driver ];
  };

  boot = {
    initrd.availableKernelModules = [
      "nvme"
      "thunderbolt"
      "xhci_pci"
      "usbhid"
    ];
    kernelModules = [ "kvm-intel" ];
  };

  system.stateVersion = "26.11";
}
