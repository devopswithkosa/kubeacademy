#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=secrets-lab
# Name of the current (Running, not terminating) app Pod.
live_pod() {
  kubectl -n "$NS" get pods -l app=app --no-headers \
    -o custom-columns=N:.metadata.name,D:.metadata.deletionTimestamp,P:.status.phase |
    awk '$2=="<none>" && $3=="Running" {print $1; exit}'
}
in_pod() { kubectl -n "$NS" exec "$(live_pod)" -c app -- "$@"; }
check_eq "defaultMode is 0400 (256)" 256 \
  jp deploy/app "$NS" '{.spec.template.spec.volumes[?(@.secret.secretName=="db-creds")].secret.defaultMode}'
check    "Rollout finished"                       wait_deploy "$NS" app 90s
check_eq "/etc/db/password has mode 400"   400    in_pod stat -L -c %a /etc/db/password
check_eq "The app can still read it" S3cr3tPass   in_pod cat /etc/db/password

checks_done
