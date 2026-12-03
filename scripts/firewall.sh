#!/usr/bin/env bash
# Source from activation; caller owns EXIT trap.
firewall_added=()
firewall_open() {
 local scope service rc
 for scope in runtime permanent; do
  local -a args=()
  [[ $scope != permanent ]] || args+=(--permanent)
  for service in http https; do
   if firewall-cmd "${args[@]}" --query-service="$service"; then continue; else rc=$?; fi
   [[ $rc == 1 ]] || return "$rc"
   firewall-cmd "${args[@]}" --add-service="$service" || return
   firewall_added+=("$scope:$service")
  done
 done
}
firewall_rollback() {
 local entry
 for entry in "${firewall_added[@]}"; do
  local -a args=()
  [[ ${entry%%:*} != permanent ]] || args+=(--permanent)
  firewall-cmd "${args[@]}" --remove-service="${entry#*:}" || true
 done
}
