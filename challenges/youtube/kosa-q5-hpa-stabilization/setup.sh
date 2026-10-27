#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
ensure_metrics_server

kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      containers:
      - name: httpd
        image: httpd:2.4-alpine
        ports:
        - containerPort: 80
        resources:
          requests: {cpu: 100m}
          limits: {cpu: 200m}
---
apiVersion: v1
kind: Service
metadata:
  name: $APP
  namespace: $NS
spec:
  selector: {app: $APP}
  ports:
  - port: 80
YAML
wait_deploy "$NS" "$APP"
