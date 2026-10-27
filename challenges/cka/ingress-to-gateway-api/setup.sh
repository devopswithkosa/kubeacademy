#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

CRDS=https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml

# Gateway API CRDs: install only if the cluster doesn't have them yet.
if ! kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1; then
  echo "Installing Gateway API v1.1.0 CRDs..."
  kubectl apply -f "$CRDS" >/dev/null
  touch "$KA_STATE/installed-gateway-crds"
fi
kubectl wait --for=condition=Established --timeout=60s \
  crd/gatewayclasses.gateway.networking.k8s.io \
  crd/gateways.gateway.networking.k8s.io \
  crd/httproutes.gateway.networking.k8s.io >/dev/null

ensure_ns "$NS"

# Self-signed certificate for the shop's hostname.
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$KA_STATE/tls.key" -out "$KA_STATE/tls.crt" \
  -subj "/CN=$HOST/O=$NS" >/dev/null 2>&1
kubectl -n "$NS" create secret tls shop-tls \
  --cert="$KA_STATE/tls.crt" --key="$KA_STATE/tls.key" \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
rm -f "$KA_STATE/tls.key" "$KA_STATE/tls.crt"

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop-web
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels: {app: shop-web}
  template:
    metadata:
      labels: {app: shop-web}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: shop-web
  namespace: $NS
spec:
  selector: {app: shop-web}
  ports:
  - name: http
    port: $SVC_PORT
    targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  namespace: $NS
spec:
  tls:
  - hosts:
    - $HOST
    secretName: shop-tls
  rules:
  - host: $HOST
    http:
      paths:
      - path: $ING_PATH
        pathType: Prefix
        backend:
          service:
            name: shop-web
            port:
              number: $SVC_PORT
---
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: nginx-class
spec:
  controllerName: example.net/nginx-gateway-controller
YAML

# Re-run: remove the answer objects if they exist.
kubectl -n "$NS" delete httproute shop-route --ignore-not-found >/dev/null
kubectl -n "$NS" delete gateway shop-gateway --ignore-not-found >/dev/null
wait_deploy "$NS" shop-web
