#!/usr/bin/env bash
set -euo pipefail
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ $(uname -m) == x86_64 ]] || fail 'x86_64 required'
[[ -r /etc/os-release ]] || fail 'Missing OS metadata'
source /etc/os-release
[[ ${ID:-} == rocky && ${VERSION_ID%%.*} == 9 ]] || fail 'Rocky Linux 9 required'
[[ $EUID == 0 ]] || fail 'Run as root'
for cmd in dnf systemctl lsblk ip; do command -v "$cmd" >/dev/null || fail "Missing $cmd"; done
printf 'UGN ServerKit host inventory (read only)\n'
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
ip -brief address
printf 'Preflight passed. No disks or services modified.\n'
