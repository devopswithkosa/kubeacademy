#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
ensure_ns "$NS"

# Replace so a re-run starts without resources again.
kubectl -n "$NS" delete deployment "$DEPLOY" --ignore-not-found >/dev/null
kubectl apply -f - <<YAML >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOY
  namespace: $NS
  labels: {app: $DEPLOY}
spec:
  replicas: 3
  selector:
    matchLabels: {app: $DEPLOY}
  template:
    metadata:
      labels: {app: $DEPLOY}
    spec:
      nodeSelector:
        kubernetes.io/hostname: $WORKER
      initContainers:
      - name: fetch-assets
        image: busybox:1.36
        command: ["sh", "-c", "echo preparing $DEPLOY assets && sleep 5"]
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
YAML
wait_deploy "$NS" "$DEPLOY" 180s
