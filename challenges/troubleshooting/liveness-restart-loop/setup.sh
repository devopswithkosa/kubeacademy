#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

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
      containers:
      - name: $DEPLOY
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        livenessProbe:
          httpGet:
            path: /
            port: $WRONG_PORT
          initialDelaySeconds: 5
          periodSeconds: 5
          failureThreshold: 2
YAML
# No readiness probe, so the rollout "succeeds" — the restarts start ~15s later.
wait_deploy "$NS" "$DEPLOY"
