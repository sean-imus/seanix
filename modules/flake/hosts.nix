{
  config,
  inputs,
  lib,
  ...
}:
{
  options.configurations.nixos = lib.mkOption {
    type = lib.types.lazyAttrsOf (
      lib.types.submodule {
        options.module = lib.mkOption { type = lib.types.deferredModule; };
      }
    );
    default = { };
  };

  config = {
    flake-file.inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake.nixosConfigurations = lib.mapAttrs (
      name: host:
      inputs.nixpkgs.lib.nixosSystem {
        modules = [
          config.flake.modules.nixos.common
          host.module
          { networking.hostName = name; }
        ];
      }
    ) config.configurations.nixos;
  };
}
