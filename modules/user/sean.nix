{ config, inputs, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake-file.inputs.home-manager = {
    url = "github:nix-community/home-manager";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.common =
    { config, pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      users = {
        mutableUsers = false;
        users.sean = {
          isNormalUser = true;
          hashedPasswordFile = config.sops.secrets.sean-password.path;
          extraGroups = [ "wheel" ];
          shell = pkgs.fish;
        };
      };

      sops.secrets.sean-password = {
        sopsFile = ../../secrets/sean-password;
        format = "binary";
        neededForUsers = true;
      };

      programs.fish = {
        enable = true;
        generateCompletions = false;
        useBabelfish = true;
      };

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "bak";
        overwriteBackup = true;
        sharedModules = [ homeManager.common ];
        users.sean.home.stateVersion = "26.11";
      };
    };
}
