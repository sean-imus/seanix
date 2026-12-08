{
  flake.lib.hideDesktopEntries =
    pkgs: package: names:
    pkgs.lib.genAttrs' names (
      name:
      pkgs.lib.nameValuePair "applications/${name}.desktop" {
        source = pkgs.runCommandLocal "${name}-nodisplay.desktop" { } ''
          sed '/^\[Desktop Entry\]$/a NoDisplay=true' ${package}/share/applications/${name}.desktop > $out
        '';
      }
    );
}
