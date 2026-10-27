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
check_match "app references app-config through env/envFrom" 'app-config' \
  jp deploy/app "$NS" '{.spec.template.spec.containers[0].envFrom[*].configMapRef.name} {.spec.template.spec.containers[0].env[*].valueFrom.configMapKeyRef.name}'
check    "Rollout finished"                    wait_deploy "$NS" app 90s
check_eq "GREETING=hello inside the container" hello in_pod printenv GREETING

checks_done
