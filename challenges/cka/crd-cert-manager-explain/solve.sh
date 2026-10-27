#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl get crd | grep cert-manager.io > "$HOME/$CRDS_FILE"
kubectl explain "certificate.spec.$FIELD" > "$HOME/$DOC_FILE"
cat "$HOME/$CRDS_FILE" "$HOME/$DOC_FILE"
