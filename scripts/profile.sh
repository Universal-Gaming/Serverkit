#!/usr/bin/env bash
set -euo pipefail
case ${1:-} in
 linux) printf '%s\n' linux ;;
 panel) printf '%s\n' linux panel ;;
 wings) printf '%s\n' linux docker wings ;;
 full) printf '%s\n' linux panel docker wings ;;
 *) printf 'Usage: %s {linux|panel|wings|full}\n' "$0" >&2; exit 2 ;;
esac
