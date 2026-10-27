#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=gw-lab
GATEWAY_API_URL=https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml
CRDS="gatewayclasses.gateway.networking.k8s.io gateways.gateway.networking.k8s.io httproutes.gateway.networking.k8s.io"

# Install the CRDs only if any of them is missing.
missing=0
for crd in $CRDS; do
  kubectl get crd "$crd" >/dev/null 2>&1 || missing=1
done
if (( missing )); then
  touch "$KA_STATE/installed-gateway-api"
  kubectl apply -f "$GATEWAY_API_URL" >/dev/null
fi
for crd in $CRDS; do
  kubectl wait --for=condition=Established "crd/$crd" --timeout=60s >/dev/null
done

ensure_ns "$NS"
for v in v1 v2; do
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: store-$v
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: store, version: $v}
  template:
    metadata:
      labels: {app: store, version: $v}
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: store-$v
  namespace: $NS
spec:
  selector: {app: store, version: $v}
  ports:
  - port: 80
YAML
done
wait_deploy "$NS" store-v1
wait_deploy "$NS" store-v2
