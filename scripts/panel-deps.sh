#!/usr/bin/env bash
set -euo pipefail
case ${1:-} in
 --plan) echo 'Rocky 9: PHP 8.3, MariaDB, Redis, Nginx, Composer, Certbot, SELinux utilities'; exit 0;;
 --apply) [[ $# == 1 ]] || exit 2;;
 *) exit 2;;
esac
bash "$(dirname "$0")/preflight.sh"
dnf -y install epel-release
dnf -y module enable php:8.3
dnf -y install php php-cli php-fpm php-gd php-mysqlnd php-mbstring php-bcmath php-xml php-intl php-pecl-zip mariadb-server redis nginx curl tar unzip composer certbot policycoreutils-python-utils libselinux-utils
php -r 'exit(version_compare(PHP_VERSION,"8.3","<") ? 1 : 0);'
composer --version
