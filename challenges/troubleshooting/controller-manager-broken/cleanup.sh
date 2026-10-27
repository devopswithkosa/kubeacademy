#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

bash "$CHALLENGE_DIR/restore.sh" || true
kubectl delete namespace "$NS" --ignore-not-found --wait=false
rm -f "$KA_STATE/kube-controller-manager.yaml" "$KA_STATE/broken.yaml"
true
