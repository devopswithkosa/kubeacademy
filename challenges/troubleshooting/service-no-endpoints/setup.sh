#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels: {app: $APP, tier: $TIER}
  template:
    metadata:
      labels: {app: $APP, tier: $TIER}
    spec:
      containers:
      - name: api
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: $APP
  namespace: $NS
spec:
  selector:
    app: $BAD_APP
  ports:
  - name: http
    port: 80
    targetPort: $BAD_PORT
YAML
wait_deploy "$NS" "$APP"
