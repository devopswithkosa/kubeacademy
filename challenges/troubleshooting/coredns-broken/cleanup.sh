#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

bash "$CHALLENGE_DIR/restore.sh" || true
kubectl delete namespace "${NS:-dns-check}" --ignore-not-found --wait=false
rm -f "$KA_STATE/Corefile" "$KA_STATE/Corefile.broken"
true
