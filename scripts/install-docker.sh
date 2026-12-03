#!/usr/bin/env bash
set -euo pipefail
[[ ${1:-} == --apply || ${1:-} == --plan ]] || exit 2
if [[ $1 == --plan ]]; then
  echo 'Install Docker CE from official Rocky repository; enable Docker; verify daemon'
  exit 0
fi
bash "$(dirname "$0")/preflight.sh"
dnf -y install dnf-plugins-core
dnf config-manager --add-repo https://download.docker.com/linux/rocky/docker-ce.repo
dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
docker info >/dev/null
