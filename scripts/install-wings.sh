#!/usr/bin/env bash
set -euo pipefail
if [[ $# == 1 && $1 == --plan ]]; then
  echo 'Install verified Wings binary and private configuration; enable service after manual review'
  exit 0
fi
[[ $# == 4 && $1 == --apply && $3 =~ ^[a-fA-F0-9]{64}$ ]] || { echo 'Usage: install-wings.sh --apply VERSION SHA256 CONFIG_FILE' >&2; exit 2; }
[[ $2 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ && -f $4 && ! -L $4 ]] || exit 2
bash "$(dirname "$0")/preflight.sh"
[[ ! -e /etc/pterodactyl/config.yml && ! -e /usr/local/bin/wings && ! -e /etc/systemd/system/wings.service ]] || { echo 'Existing installation; refusing overwrite' >&2; exit 1; }
systemctl is-active --quiet docker
umask 077
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' "https://github.com/pterodactyl/wings/releases/download/$2/wings_linux_amd64" -o "$tmp/wings"
printf '%s  %s\n' "$3" "$tmp/wings" | sha256sum -c -
install -d -m 0700 /etc/pterodactyl
install -m 0600 -- "$4" /etc/pterodactyl/config.yml
install -m 0755 "$tmp/wings" /usr/local/bin/wings
cat > /etc/systemd/system/wings.service <<'UNIT'
[Unit]
Description=Pterodactyl Wings
After=docker.service network-online.target
Requires=docker.service
[Service]
User=root
WorkingDirectory=/etc/pterodactyl
ExecStart=/usr/local/bin/wings
Restart=on-failure
RestartSec=5
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
echo 'Review node configuration, TLS and firewall before running systemctl enable --now wings'
