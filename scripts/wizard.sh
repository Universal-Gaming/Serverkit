#!/usr/bin/env bash
set -euo pipefail
base=$(cd -- "$(dirname -- "$0")" && pwd)
printf '%s\n' 'UGN ServerKit' '1) Linux only' '2) Panel' '3) Wings' '4) Full installation' '5) Exit'
read -r choice || exit 2
case $choice in
 1|5) exit 0;;
 2|3|4) ;;
 *) exit 2;;
esac
if [[ $choice == 2 || $choice == 4 ]]; then
 read -rp 'Panel version: ' version
 read -rp 'Trusted Panel SHA256: ' checksum
 read -rp 'Panel hostname: ' host
 bash "$base/install-panel.sh" --plan
 read -rp 'Type INSTALL to proceed: ' confirm
 [[ $confirm == INSTALL ]] || exit 0
 bash "$base/install-panel.sh" --apply "$version" "$checksum" "$host"
fi
if [[ $choice == 3 || $choice == 4 ]]; then
 read -rp 'Wings version: ' version
 read -rp 'Trusted Wings SHA256: ' checksum
 read -rp 'Node configuration file: ' config
 read -rp 'Type INSTALL to install Docker and Wings: ' confirm
 [[ $confirm == INSTALL ]] || exit 0
 bash "$base/install-docker.sh" --apply
 bash "$base/install-wings.sh" --apply "$version" "$checksum" "$config"
fi
