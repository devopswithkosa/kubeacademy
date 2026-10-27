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
check_eq "ConfigMap GREETING is hola"          hola  jp configmap/app-config "$NS" '{.data.GREETING}'
check_eq "The mounted file was updated live"   hola  in_pod cat /etc/app/GREETING
check_eq "The env var did NOT change (no restart yet)" hello in_pod printenv GREETING

checks_done
