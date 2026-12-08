# publish: put a static HTML file or folder online at https://<name>.seanix.de
# via the Jellyfin server (reached over Tailscale as the SSH host `jellyfin-ts`).
{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "publish";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.curl
        pkgs.openssh
        pkgs.rsync
      ];
      text = builtins.readFile ./publish.sh;
    })
  ];
}
