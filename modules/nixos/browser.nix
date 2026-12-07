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

  mimeTypes = [
    "text/html"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
  ];

  updateUrl = builtins.toJSON {
    external_update_url = "https://clients2.google.com/service/update2/crx";
  };
in
{
  programs.chromium = {
    enable = true;
    extraOpts = {
      DefaultBrowserSettingEnabled = false;
      PasswordManagerEnabled = false;
    };
    initialPrefs.browser.custom_chrome_frame = false;
  };

  home-manager.sharedModules = [
    {
      home.packages = lib.mapAttrsToList (
        key: _:
        pkgs.writeShellScriptBin "chromium-${key}" ''
          export CHROME_DESKTOP=chromium-${key}.desktop
          exec ${lib.getExe pkgs.chromium} \
            --password-store=basic \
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
            mimeType = mimeTypes;
          }
        ) profiles;
        mimeApps = {
          enable = true;
          defaultApplications = lib.genAttrs mimeTypes (_: "chromium-privat.desktop");
        };
      };
    }
  ];
}
