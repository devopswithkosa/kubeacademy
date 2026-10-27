#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

worker=$(ka_worker)
[[ -n "$worker" ]] && kubectl uncordon "$worker" >/dev/null 2>&1
kubectl delete namespace drain-lab --ignore-not-found --wait=false
exit 0
