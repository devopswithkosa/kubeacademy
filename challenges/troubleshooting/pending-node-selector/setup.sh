#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# Start from a clean slate: no node carries the label yet.
kubectl label nodes --all "$LABEL_KEY-" >/dev/null 2>&1 || true

kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOY
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels: {app: $DEPLOY}
  template:
    metadata:
      labels: {app: $DEPLOY}
    spec:
      nodeSelector:
        $LABEL_KEY: $LABEL_VALUE
      containers:
      - name: worker
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
YAML
# Don't wait: the Pods are meant to stay Pending.
