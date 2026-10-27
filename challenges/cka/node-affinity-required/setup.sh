#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
# Re-runs: no node carries the label yet.
for node in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do
  kubectl label node "$node" "$LABEL_KEY-" >/dev/null 2>&1 || true
done

kubectl -n "$NS" delete deployment "$APP" --ignore-not-found --wait=true >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
  labels: {app: $APP}
spec:
  replicas: $REPLICAS
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      containers:
      - name: $APP
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
YAML
wait_deploy "$NS" "$APP" 180s
