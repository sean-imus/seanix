{
  lib,
  pkgs,
  ...
}:
{
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "claude-code" ];

  home-manager.sharedModules = [
    {
      home.shellAliases.c = "claude";

      programs.claude-code = {
        enable = true;
        mutableSettings = true;

        settings.permissions.allow = [ "mcp__plugin_hm_nixos" ];

        mcpServers.nixos.command = lib.getExe pkgs.mcp-nixos;

        lspServers.nix = {
          command = lib.getExe pkgs.nixd;
          extensionToLanguage.".nix" = "nix";
        };
      };
    }
  ];
}
