#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=startup-lab
ensure_ns "$NS"
# Deliberately broken: liveness gives up (~15s) before the app has booted (30s).
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: slow
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: slow}
  template:
    metadata:
      labels: {app: slow}
    spec:
      terminationGracePeriodSeconds: 5
      containers:
      - name: app
        image: nginx:1.27-alpine
        command: ["sh", "-c", "echo booting...; sleep 30; echo ready; exec nginx -g 'daemon off;'"]
        ports:
        - containerPort: 80
        livenessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 5
          failureThreshold: 3
YAML
