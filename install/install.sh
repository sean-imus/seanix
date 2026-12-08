set -eu

export NIX_CONFIG='experimental-features = nix-command flakes
download-buffer-size = 268435456
http-connections = 64'
usb=$1
host=${2:-}
repo=$(dirname "$(dirname "$(readlink -f "$0")")")
total=$(grep -c '^step ' "$0")
n=0
agekey=$usb/Privat/age-key.txt

[ -f "$agekey" ] || { echo "Missing $agekey" >&2; exit 1; }

hosts=$(nix eval --raw "$repo#nixosConfigurations" --apply 'c: toString (builtins.attrNames c)')
if [ -z "$host" ]; then
  printf 'Hosts: %s\nInstall which host? ' "$hosts"
  read -r host
fi
case " $hosts " in
  *" $host "*) ;;
  *) echo "Unknown host: $host" >&2; exit 1 ;;
esac
config="$repo#nixosConfigurations.$host.config"

banner() {
  printf '\033[H\033[2J\033[3J\n  \033[1m%s\033[0m\n\n' "$1"
}

step() {
  n=$((n + 1))
  banner "[$n/$total] $1"
}

step "Partitioning, encrypting and formatting the disk"
nix run "$config.system.build.destroyFormatMount"

step "Creating the swapfile"
nix eval --raw "$config.swapDevices" \
  --apply 'd: builtins.concatStringsSep "" (map (s: "${s.device} ${toString s.size}\n") d)' |
  while read -r device size; do
    fallocate -l "${size}M" "/mnt$device"
    chmod 600 "/mnt$device"
    mkswap "/mnt$device"
  done

step "Placing the sops age key"
install -Dm600 "$agekey" /mnt/var/lib/sops-nix/key.txt

step "Installing NixOS"
nixos-install --no-channel-copy --no-root-password --flake "$repo#$host"

step "Moving the config into the home directory"
mv "$repo" /mnt/home/sean/seanix
chown -R 1000:100 /mnt/home/sean

banner "Installation finished"
printf '  Reboot now? [Y/n] '
read -r answer
case $answer in
  ''|y|Y) reboot ;;
esac
