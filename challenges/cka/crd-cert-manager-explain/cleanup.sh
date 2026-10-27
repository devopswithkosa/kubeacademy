#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

rm -f "$HOME/${CRDS_FILE:-cert-manager-crds.yaml}" "$HOME/${DOC_FILE:-certificate-subject.txt}"

if [[ -f "$KA_STATE/installed-crds" ]]; then
  for crd in certificaterequests certificates challenges.acme clusterissuers issuers orders.acme; do
    kubectl delete crd "$crd.cert-manager.io" --ignore-not-found --wait=false >/dev/null 2>&1 || true
  done
  rm -f "$KA_STATE/installed-crds"
fi
if [[ -f "$KA_STATE/created-namespace" ]]; then
  kubectl delete namespace cert-manager --ignore-not-found --wait=false >/dev/null 2>&1 || true
  rm -f "$KA_STATE/created-namespace"
fi
true
