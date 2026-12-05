{
  config,
  inputs,
  pkgs,
  ...
}:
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
    sopsFile = ../secrets/sean-password;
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
    extraSpecialArgs = { inherit inputs; };
  };

  home-manager.users.sean = {
    imports = [
      ./home/appearance.nix
      ./home/browser.nix
      ./home/desktop-shell.nix
      ./home/editor.nix
      ./home/extra-apps.nix
      ./home/git.nix
      ./home/launcher.nix
      ./home/niri
      ./home/shell.nix
      ./home/terminal.nix
    ];

    home.stateVersion = "26.11";
  };
}
