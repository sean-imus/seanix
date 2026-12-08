{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      gtk = {
        enable = true;
        colorScheme = "dark";
        theme = {
          name = "Everforest-Dark";
          package = pkgs.everforest-gtk-theme;
        };
        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };
        font = {
          name = "JetBrainsMono Nerd Font";
          package = pkgs.nerd-fonts.jetbrains-mono;
          size = 10;
        };
      };

      fonts.fontconfig.defaultFonts.monospace = [ "JetBrainsMono Nerd Font" ];

      home.pointerCursor = {
        enable = true;
        name = "everforest-cursors";
        package = pkgs.everforest-cursors;
        size = 24;
        gtk.enable = true;
      };
    };
}
