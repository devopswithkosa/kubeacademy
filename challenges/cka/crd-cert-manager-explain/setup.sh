#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

CRDS_URL=https://github.com/cert-manager/cert-manager/releases/download/v1.14.0/cert-manager.crds.yaml

# Only remember "we installed it" the first time, so a re-run doesn't forget.
if ! kubectl get namespace cert-manager >/dev/null 2>&1; then
  touch "$KA_STATE/created-namespace"
fi
ensure_ns cert-manager

if ! kubectl get crd certificates.cert-manager.io >/dev/null 2>&1; then
  touch "$KA_STATE/installed-crds"
  kubectl apply -f "$CRDS_URL" >/dev/null
fi
kubectl wait --for=condition=Established --timeout=60s \
  crd/certificates.cert-manager.io crd/issuers.cert-manager.io >/dev/null

rm -f "$HOME/$CRDS_FILE" "$HOME/$DOC_FILE"
echo "cert-manager CRDs are installed"
