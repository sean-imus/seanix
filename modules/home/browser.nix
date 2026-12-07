{
  lib,
  pkgs,
  ...
}:
let
  profiles = {
    work-admin = "Work-Admin";
    work-normal = "Work-Normal";
    school = "School";
    privat = "Privat";
  };

  ublockLite = "ddkjiahejlhfcafbddmgiahcphecmpfh";
  vimium = "dbepggeogbaibhgnhhndojpepiihcmeb";
  claude = "fcoeoabgfenejglbffodgkkbkcdhcgfn";

  extensionsFor =
    key:
    [
      ublockLite
      vimium
    ]
    ++ lib.optional (key == "privat") claude;

  updateUrl = builtins.toJSON {
    external_update_url = "https://clients2.google.com/service/update2/crx";
  };
in
{
  home.packages = lib.mapAttrsToList (
    key: _:
    pkgs.writeShellScriptBin "chromium-${key}" ''
      exec ${lib.getExe pkgs.chromium} \
        --password-store=basic \
        --force-dark-mode \
        --user-data-dir="$HOME/.config/chromium-${key}" "$@"
    ''
  ) profiles;

  home.file = lib.concatMapAttrs (
    key: _:
    lib.genAttrs' (extensionsFor key) (
      id: lib.nameValuePair ".config/chromium-${key}/External Extensions/${id}.json" { text = updateUrl; }
    )
  ) profiles;

  xdg = {
    desktopEntries = lib.mapAttrs' (
      key: name:
      lib.nameValuePair "chromium-${key}" {
        name = "Chromium (${name})";
        genericName = "Web Browser";
        exec = "chromium-${key} %U";
        icon = "chromium";
        categories = [
          "Network"
          "WebBrowser"
        ];
        mimeType = [
          "text/html"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
        ];
      }
    ) profiles;
    mimeApps = {
      enable = true;
      defaultApplications = lib.genAttrs [
        "application/json"
        "application/pdf"
        "image/avif"
        "image/bmp"
        "image/gif"
        "image/jpeg"
        "image/png"
        "image/svg+xml"
        "image/webp"
        "text/html"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ] (_: "chromium-privat.desktop");
    };
  };
}
