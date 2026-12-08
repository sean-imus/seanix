{ inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.common = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  };

  flake.modules.homeManager.common =
    { osConfig, pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellScriptBin "sops" ''
          export SOPS_AGE_KEY="''${SOPS_AGE_KEY:-$(sudo cat ${osConfig.sops.age.keyFile})}"
          exec ${pkgs.sops}/bin/sops "$@"
        '')
      ];
    };
}
