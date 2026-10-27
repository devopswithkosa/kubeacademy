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
check_eq "No env var comes from a Secret" "" \
  jp deploy/app "$NS" '{.spec.template.spec.containers[0].env[*].valueFrom.secretKeyRef.name}{.spec.template.spec.containers[0].envFrom[*].secretRef.name}'
check_match "A volume uses Secret db-creds" 'db-creds' \
  jp deploy/app "$NS" '{.spec.template.spec.volumes[*].secret.secretName}'
check_match "It is mounted at /etc/db" '(^| )/etc/db/?( |$)' \
  jp deploy/app "$NS" '{.spec.template.spec.containers[0].volumeMounts[*].mountPath}'
check    "Rollout finished"                            wait_deploy "$NS" app 90s
check_eq "/etc/db/password holds the password" S3cr3tPass in_pod cat /etc/db/password
check_sh "DB_PASSWORD is gone from the environment" 'out=$(in_pod env) && ! grep -q "^DB_PASSWORD=" <<<"$out"'

checks_done
