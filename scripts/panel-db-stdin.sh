#!/usr/bin/env bash
set -euo pipefail
[[ $# == 0 ]] || exit 2
IFS= read -r password || exit 2
[[ $password =~ ^[a-f0-9]{64}$ ]] || exit 2
printf "CREATE DATABASE panel CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\nCREATE USER 'pterodactyl'@'localhost' IDENTIFIED BY '%s';\nGRANT ALL PRIVILEGES ON panel.* TO 'pterodactyl'@'localhost';\n" "$password"
