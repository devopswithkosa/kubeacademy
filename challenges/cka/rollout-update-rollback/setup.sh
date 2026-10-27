#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# Start every run with a fresh revision history (revision 1 only).
kubectl -n "$NS" delete deployment "$APP" --cascade=foreground --ignore-not-found --wait=true >/dev/null

kubectl create -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
  labels: {app: $APP}
spec:
  replicas: 2
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      containers:
      - name: nginx
        image: nginx:$OLD_TAG
        ports:
        - containerPort: 80
        resources:
          requests: {cpu: 10m, memory: 16Mi}
YAML

as_root mkdir -p "$(dirname "$HISTORY_FILE")"
as_root rm -f "$HISTORY_FILE"
wait_deploy "$NS" "$APP" 180s
