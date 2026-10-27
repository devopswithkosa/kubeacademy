#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: $REPLICAS
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: app
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 50m, memory: $BIG_REQ}
          limits:   {memory: $BIG_REQ}
YAML
# Not waiting: the Pods are meant to stay Pending.
