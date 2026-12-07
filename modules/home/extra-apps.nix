{
  lib,
  pkgs,
  ...
}:
let
  hideDesktopEntries = import ../lib/hide-desktop-entries.nix { inherit lib pkgs; };
in
{
  home.packages = [
    pkgs.libreoffice-stable
    pkgs.xournalpp
  ];

  programs.imv.enable = true;

  programs.mpv = {
    enable = true;
    config = {
      hwdec = "vaapi";
      gpu-context = "wayland";
    };
  };

  xdg = {
    dataFile =
      hideDesktopEntries pkgs.libreoffice-stable [
        "base"
        "draw"
        "impress"
        "math"
        "startcenter"
        "xsltfilter"
      ]
      // hideDesktopEntries pkgs.mpv [ "mpv" ]
      // hideDesktopEntries pkgs.imv [
        "imv"
        "imv-dir"
      ];

    mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = "com.github.xournalpp.xournalpp.desktop";
      }
      // lib.genAttrs [
        "image/avif"
        "image/bmp"
        "image/gif"
        "image/jpeg"
        "image/png"
        "image/svg+xml"
        "image/tiff"
        "image/webp"
      ] (_: "imv-dir.desktop")
      // lib.genAttrs [
        "audio/flac"
        "audio/mp4"
        "audio/mpeg"
        "audio/ogg"
        "audio/opus"
        "audio/x-wav"
        "video/mp4"
        "video/quicktime"
        "video/webm"
        "video/x-matroska"
        "video/x-msvideo"
      ] (_: "mpv.desktop");
    };
  };
}
