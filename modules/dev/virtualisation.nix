{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.virtualisation =
    { pkgs, ... }:
    {
      virtualisation = {
        libvirtd = {
          enable = true;
          qemu = {
            package = pkgs.qemu_kvm;
            swtpm.enable = true;
          };
        };
        spiceUSBRedirection.enable = true;
      };

      systemd.tmpfiles.settings.libvirt-default-network."/var/lib/libvirt/qemu/networks/autostart/default.xml".L =
        {
          argument = "/var/lib/libvirt/qemu/networks/default.xml";
        };

      programs.virt-manager.enable = true;

      users.users.sean.extraGroups = [ "libvirtd" ];

      home-manager.sharedModules = [ homeManager.virtualisation ];
    };

  flake.modules.homeManager.virtualisation.dconf.settings."org/virt-manager/virt-manager/connections" =
    {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
}
