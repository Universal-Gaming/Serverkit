#!/usr/bin/env bash
set -euo pipefail
if [[ $# == 1 && $1 == --plan ]]; then
 echo 'Install verified Panel application, database and Laravel dependencies'; exit 0
fi
[[ $# == 4 && $1 == --apply && $2 =~ ^v1\.[0-9]+\.[0-9]+$ && $3 =~ ^[a-fA-F0-9]{64}$ && $4 =~ ^[a-zA-Z0-9]+([.-][a-zA-Z0-9]+)+$ ]] || exit 2
base=$(cd -- "$(dirname -- "$0")" && pwd)
bash "$base/preflight.sh"
[[ ! -e /var/www/pterodactyl && ! -L /var/www/pterodactyl ]] || exit 1
umask 077
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
bash "$base/panel-fetch.sh" "$2" "$3" "$tmp/panel.tar.gz"
bash "$base/panel-deps.sh" --apply
systemctl enable --now mariadb redis
install -d -m 0755 /var/www
python3 "$base/panel-extract.py" "$tmp/panel.tar.gz" /var/www/pterodactyl
cd /var/www/pterodactyl
password=$(python3 -c 'import secrets; print(secrets.token_hex(32))')
printf '%s\n' "$password" | bash "$base/panel-db-stdin.sh" | mariadb
cp .env.example .env
printf '%s\n' "$password" | python3 -c 'import sys; from pathlib import Path; p=Path(".env"); d=dict(APP_ENV="production",APP_DEBUG="false",APP_URL="https://"+sys.argv[1],DB_HOST="localhost",DB_DATABASE="panel",DB_USERNAME="pterodactyl",DB_PASSWORD=sys.stdin.readline().strip(),CACHE_DRIVER="redis",SESSION_DRIVER="redis",QUEUE_CONNECTION="redis"); p.write_text("\n".join([l for l in p.read_text().splitlines() if l.split("=",1)[0] not in d]+[k+"="+v for k,v in d.items()])+"\n")' "$4"
unset password
getent passwd pterodactyl >/dev/null || useradd --system --home-dir /var/www/pterodactyl --shell /sbin/nologin pterodactyl
chown -R pterodactyl:pterodactyl /var/www/pterodactyl
chmod 0750 /var/www/pterodactyl
chmod 0600 .env
runuser -u pterodactyl -- composer install --no-dev --optimize-autoloader --no-interaction
runuser -u pterodactyl -- php artisan key:generate --force
runuser -u pterodactyl -- php artisan migrate --seed --force
runuser -u pterodactyl -- php artisan p:user:make
 echo 'Panel application installed; configure TLS, PHP-FPM, Nginx and queue before exposure.'
