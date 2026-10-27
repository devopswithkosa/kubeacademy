#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace topology-lab --ignore-not-found --wait=false
WORKER=$(ka_worker)
[[ -n "$WORKER" ]] && kubectl uncordon "$WORKER" >/dev/null 2>&1
true
