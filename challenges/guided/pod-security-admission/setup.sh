#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=psa-lab
ensure_ns "$NS"
for mode in enforce warn audit; do
  kubectl label namespace "$NS" "pod-security.kubernetes.io/$mode-" >/dev/null 2>&1 || true
  kubectl label namespace "$NS" "pod-security.kubernetes.io/$mode-version-" >/dev/null 2>&1 || true
done
kubectl -n "$NS" delete deployment web --ignore-not-found >/dev/null
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
YAML
wait_deploy "$NS" web
