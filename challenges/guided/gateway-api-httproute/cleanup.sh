#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

GATEWAY_API_URL=https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml

kubectl delete namespace gw-lab --ignore-not-found --wait=false
kubectl delete gatewayclass lab-gc --ignore-not-found >/dev/null 2>&1 || true

# Remove the CRDs only if this lab installed them.
if [[ -f "$KA_STATE/installed-gateway-api" ]]; then
  kubectl delete -f "$GATEWAY_API_URL" --ignore-not-found --wait=false >/dev/null 2>&1 || true
  for crd in gatewayclasses gateways httproutes grpcroutes referencegrants; do
    kubectl delete crd "$crd.gateway.networking.k8s.io" --ignore-not-found --wait=false >/dev/null 2>&1 || true
  done
  rm -f "$KA_STATE/installed-gateway-api"
fi
exit 0
