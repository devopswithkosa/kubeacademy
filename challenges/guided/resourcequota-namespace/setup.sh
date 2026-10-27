#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=quota-lab
ensure_ns "$NS"
kubectl -n "$NS" delete resourcequota --all >/dev/null 2>&1 || true
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels: {app: shop}
  template:
    metadata:
      labels: {app: shop}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
YAML
wait_deploy "$NS" shop
