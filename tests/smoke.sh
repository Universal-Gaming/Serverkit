#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../scripts"
for script in *.sh; do bash -n "$script"; done
bash install-docker.sh --plan | grep -q 'official Rocky repository'
if bash install-docker.sh --invalid; then exit 1; else test "$?" -eq 2; fi
echo PASS
