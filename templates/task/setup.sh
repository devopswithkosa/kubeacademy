#!/usr/bin/env bash
# Builds the starting state. Must be safe to re-run.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"          # NS comes from vars.sh

kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: demo
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: demo}
  template:
    metadata:
      labels: {app: demo}
    spec:
      containers:
      - name: app
        image: nginx:1.27-alpine
YAML
