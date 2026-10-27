#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" get ingress shop -o yaml >/dev/null

kubectl apply -f - <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: shop-gateway
  namespace: $NS
spec:
  gatewayClassName: nginx-class
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: $HOST
    tls:
      mode: Terminate
      certificateRefs:
      - kind: Secret
        name: shop-tls
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop-route
  namespace: $NS
spec:
  parentRefs:
  - name: shop-gateway
  hostnames:
  - $HOST
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: $ING_PATH
    backendRefs:
    - name: shop-web
      port: $SVC_PORT
YAML
kubectl -n "$NS" get gateway,httproute
