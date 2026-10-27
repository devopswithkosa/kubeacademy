#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
[[ -n "$WORKER" ]] && kubectl uncordon "$WORKER" >/dev/null 2>&1
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1
true
