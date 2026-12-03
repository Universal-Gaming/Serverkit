#!/usr/bin/env bash
set -euo pipefail
[[ $# == 3 ]] || { echo 'Usage: build-iso.sh Rocky-DVD.iso SHA256 output.iso' >&2; exit 2; }
[[ $2 =~ ^[a-fA-F0-9]{64}$ && -f $1 && ! -e $3 && ! -L $3 ]] || exit 2
actual=$(sha256sum < "$1"); [[ ${actual%% *} == "${2,,}" ]] || { echo 'Checksum mismatch' >&2; exit 1; }
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
command -v ksvalidator >/dev/null
command -v mkksiso >/dev/null
ksvalidator -v RHEL9 "$base/../kickstart/rocky9.ks"
mkksiso --add "$base" --ks "$base/../kickstart/rocky9.ks" "$1" "$3"
sha256sum -- "$3"
