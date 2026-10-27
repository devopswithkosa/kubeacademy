#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

CRDS=https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml

kubectl delete namespace "$NS" --ignore-not-found --wait=false
kubectl delete gatewayclass nginx-class --ignore-not-found >/dev/null 2>&1

# Remove the CRDs only if this lab installed them.
if [[ -f "$KA_STATE/installed-gateway-crds" ]]; then
  kubectl delete -f "$CRDS" --ignore-not-found >/dev/null 2>&1 ||
    kubectl delete crd gatewayclasses.gateway.networking.k8s.io gateways.gateway.networking.k8s.io \
      httproutes.gateway.networking.k8s.io grpcroutes.gateway.networking.k8s.io \
      referencegrants.gateway.networking.k8s.io --ignore-not-found >/dev/null 2>&1
  rm -f "$KA_STATE/installed-gateway-crds"
fi
rm -f "$KA_STATE/tls.key" "$KA_STATE/tls.crt"
true
