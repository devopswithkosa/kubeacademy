#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
[[ -n "$WORKER" && -n "$TAINT_KEY" ]] && kubectl taint nodes "$WORKER" "$TAINT_KEY-" >/dev/null 2>&1
kubectl delete namespace "$NS" --ignore-not-found --wait=false
true
