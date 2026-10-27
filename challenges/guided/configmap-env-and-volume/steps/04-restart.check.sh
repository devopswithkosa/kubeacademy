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
check    "Rollout finished"                   wait_deploy "$NS" app 90s
check_eq "GREETING env var is now hola" hola  in_pod printenv GREETING
check_eq "The file still says hola"     hola  in_pod cat /etc/app/GREETING

checks_done
