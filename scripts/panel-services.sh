#!/usr/bin/env bash
set -euo pipefail
[[ $# == 2 && $1 =~ ^[a-zA-Z0-9]+([.-][a-zA-Z0-9]+)+$ ]] || exit 2
host=$1
out=$2
[[ -d $out ]] || exit 2
umask 022
cat > "$out/pterodactyl-queue.service" <<'UNIT'
[Unit]
Description=Pterodactyl queue worker
After=network.target mariadb.service redis.service
[Service]
User=pterodactyl
Group=pterodactyl
WorkingDirectory=/var/www/pterodactyl
ExecStart=/usr/bin/php artisan queue:work --queue=high,standard,low --sleep=3 --tries=3
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
[Install]
WantedBy=multi-user.target
UNIT
cat > "$out/pterodactyl-schedule.service" <<'UNIT'
[Unit]
Description=Pterodactyl scheduler
[Service]
Type=oneshot
User=pterodactyl
WorkingDirectory=/var/www/pterodactyl
ExecStart=/usr/bin/php artisan schedule:run
NoNewPrivileges=true
UNIT
cat > "$out/pterodactyl-schedule.timer" <<'UNIT'
[Unit]
Description=Run Pterodactyl scheduler every minute
[Timer]
OnCalendar=*-*-* *:*:00
AccuracySec=1s
[Install]
WantedBy=timers.target
UNIT
cat > "$out/pterodactyl-pool.conf" <<'POOL'
[pterodactyl]
user = pterodactyl
group = pterodactyl
listen = /run/php-fpm/pterodactyl.sock
listen.owner = nginx
listen.group = nginx
listen.mode = 0660
pm = ondemand
pm.max_children = 16
POOL
cat > "$out/pterodactyl-nginx.conf" <<NGINX
server {
 listen 443 ssl;
 server_name $host;
 ssl_certificate /etc/letsencrypt/live/$host/fullchain.pem;
 ssl_certificate_key /etc/letsencrypt/live/$host/privkey.pem;
 root /var/www/pterodactyl/public;
 index index.php;
 location / { try_files \$uri \$uri/ /index.php?\$query_string; }
 location = /index.php {
  include fastcgi_params;
  fastcgi_param SCRIPT_FILENAME \$document_root/index.php;
  fastcgi_param HTTPS on;
  fastcgi_pass unix:/run/php-fpm/pterodactyl.sock;
 }
 location ~ \.php$ { return 404; }
 location ~ /\. { deny all; }
}
NGINX
