#!/usr/bin/env bash
set -euo pipefail
[[ $# == 1 && $1 =~ ^[a-zA-Z0-9]+([.-][a-zA-Z0-9]+)+$ ]] || exit 2
host=$1
base=$(cd -- "$(dirname -- "$0")" && pwd)
[[ -f /var/www/pterodactyl/artisan ]] || exit 1
source "$base/firewall.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
bash "$base/panel-services.sh" "$host" "$tmp"
files=(pterodactyl-nginx.conf pterodactyl-pool.conf pterodactyl-queue.service pterodactyl-schedule.service pterodactyl-schedule.timer)
paths=(/etc/nginx/conf.d/pterodactyl.conf /etc/php-fpm.d/pterodactyl.conf /etc/systemd/system/pterodactyl-queue.service /etc/systemd/system/pterodactyl-schedule.service /etc/systemd/system/pterodactyl-schedule.timer)
for path in "${paths[@]}"; do [[ ! -e $path && ! -L $path ]] || exit 1; done
created=()
labels=()
started=()
enabled=()
rollback() { firewall_rollback; for label in "${labels[@]}"; do semanage fcontext -d "$label" || true; done; restorecon -RF /var/www/pterodactyl || true; for unit in "${started[@]}"; do systemctl stop "$unit" || true; done; for unit in "${enabled[@]}"; do systemctl disable "$unit" || true; done; for path in "${created[@]}"; do rm -f -- "$path"; done; systemctl daemon-reload || true; }
trap 'rollback; rm -rf -- "$tmp"' EXIT
firewall_open
if [[ ! -s /etc/letsencrypt/live/$host/fullchain.pem || ! -s /etc/letsencrypt/live/$host/privkey.pem ]]; then
 certbot certonly --standalone --non-interactive --agree-tos --register-unsafely-without-email --cert-name "$host" -d "$host"
fi
[[ -s /etc/letsencrypt/live/$host/fullchain.pem && -s /etc/letsencrypt/live/$host/privkey.pem ]]
for i in "${!files[@]}"; do install -m 0644 "$tmp/${files[i]}" "${paths[i]}"; created+=("${paths[i]}"); done
chmod 0755 /var/www/pterodactyl
chmod 0600 /var/www/pterodactyl/.env
if selinuxenabled; then
 for dir in storage bootstrap/cache; do
  label="/var/www/pterodactyl/$dir(/.*)?"
  semanage fcontext -a -t httpd_sys_rw_content_t "$label"
  labels+=("$label")
 done
fi
restorecon -RF /var/www/pterodactyl
php-fpm -t
nginx -t
systemctl daemon-reload
for unit in php-fpm nginx pterodactyl-queue.service pterodactyl-schedule.timer; do
 if ! systemctl is-enabled --quiet "$unit"; then enabled+=("$unit"); systemctl enable "$unit"; fi
 if ! systemctl is-active --quiet "$unit"; then started+=("$unit"); systemctl start "$unit"; else systemctl reload-or-restart "$unit"; fi
done
# Standalone renewal requires port 80 to remain available.
if [[ -f /etc/letsencrypt/renewal/$host.conf ]]; then
 unit=certbot-renew.timer
 if ! systemctl is-enabled --quiet "$unit"; then enabled+=("$unit"); systemctl enable "$unit"; fi
 if ! systemctl is-active --quiet "$unit"; then started+=("$unit"); systemctl start "$unit"; fi
fi
trap 'rm -rf -- "$tmp"' EXIT
