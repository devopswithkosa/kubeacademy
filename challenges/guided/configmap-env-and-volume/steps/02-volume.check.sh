#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=config-lab
# Name of the current (Running, not terminating) app Pod.
live_pod() {
  kubectl -n "$NS" get pods -l app=app --no-headers \
    -o custom-columns=N:.metadata.name,D:.metadata.deletionTimestamp,P:.status.phase |
    awk '$2=="<none>" && $3=="Running" {print $1; exit}'
}
in_pod() { kubectl -n "$NS" exec "$(live_pod)" -c app -- "$@"; }
check_match "A volume uses ConfigMap app-config" 'app-config' \
  jp deploy/app "$NS" '{.spec.template.spec.volumes[*].configMap.name}'
check_match "It is mounted at /etc/app" '(^| )/etc/app( |$)' \
  jp deploy/app "$NS" '{.spec.template.spec.containers[0].volumeMounts[*].mountPath}'
check_eq "The mount does not use subPath" "" \
  jp deploy/app "$NS" '{.spec.template.spec.containers[0].volumeMounts[*].subPath}'
check    "Rollout finished"                          wait_deploy "$NS" app 90s
check_eq "/etc/app/GREETING contains hello"   hello  in_pod cat /etc/app/GREETING
check_eq "GREETING env var is still hello"    hello  in_pod printenv GREETING

checks_done
