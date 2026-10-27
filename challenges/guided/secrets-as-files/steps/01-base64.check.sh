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
check    "Secret api-token exists"          kubectl -n "$NS" get secret api-token
check_eq "It is an Opaque secret"  Opaque   jp secret/api-token "$NS" '{.type}'
check_sh "token decodes to t0ps3cret" '
  [[ "$(jp secret/api-token "$NS" "{.data.token}" | base64 -d)" == t0ps3cret ]]
'

checks_done
