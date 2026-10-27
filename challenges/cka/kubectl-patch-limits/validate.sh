#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

DEP=deploy/$DEPLOY
R='{.spec.template.spec.containers[?(@.name=="nginx")].resources'

cpu() { to_millicores "$("$@")"; }
mem() { to_mebibytes "$("$@")"; }

check_eq "CPU limit is $CPU_LIMIT"           "$CPU_LIMIT_M"  cpu jp "$DEP" "$NS" "$R.limits.cpu}"
check_eq "Memory limit is $MEM_LIMIT"       "$MEM_LIMIT_MI"  mem jp "$DEP" "$NS" "$R.limits.memory}"
guard_eq "CPU request is still 100m"   100  cpu jp "$DEP" "$NS" "$R.requests.cpu}"
guard_eq "Memory request is still 128Mi" 128 mem jp "$DEP" "$NS" "$R.requests.memory}"
guard_eq "Deployment still wants 2 replicas"  2  jp "$DEP" "$NS" '{.spec.replicas}'
guard    "Rollout is complete"                   wait_deploy "$NS" "$DEPLOY" 60s
guard_eq "2 replicas are available"           2  jp "$DEP" "$NS" '{.status.availableReplicas}'
check_sh "Running Pods have the new limits" '
  lines=$(jp pods "$NS" "{range .items[?(@.status.phase==\"Running\")]}{.metadata.deletionTimestamp}|{.spec.containers[?(@.name==\"nginx\")].resources.limits.cpu}|{.spec.containers[?(@.name==\"nginx\")].resources.limits.memory}{\"\n\"}{end}" |
    grep "^|")
  [[ $(grep -c . <<<"$lines") -ge 2 ]] || exit 1
  while IFS="|" read -r _ c m; do
    [[ $(to_millicores "$c") == "$CPU_LIMIT_M" && $(to_mebibytes "$m") == "$MEM_LIMIT_MI" ]] || exit 1
  done <<<"$lines"
'

checks_done
