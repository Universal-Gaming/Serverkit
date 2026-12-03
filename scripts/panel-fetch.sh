#!/usr/bin/env bash
set -euo pipefail
[[ $# == 3 && $1 =~ ^v1\.[0-9]+\.[0-9]+$ && $2 =~ ^[a-fA-F0-9]{64}$ ]] || exit 2
[[ ! -e $3 && ! -L $3 ]] || exit 2
umask 077
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' "https://github.com/pterodactyl/panel/releases/download/$1/panel.tar.gz" -o "$tmp/panel.tar.gz"
printf '%s  %s\n' "$2" "$tmp/panel.tar.gz" | sha256sum -c -
( set -o noclobber; cat "$tmp/panel.tar.gz" > "$3" )
