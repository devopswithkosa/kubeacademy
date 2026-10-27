#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace pdb-lab --ignore-not-found --wait=false
# In case a real (non dry-run) drain was tried during the lab.
WORKER=$(ka_worker)
[[ -n "$WORKER" ]] && kubectl uncordon "$WORKER" >/dev/null 2>&1
true
