#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
kubectl -n "$NS" delete pdb --all --ignore-not-found >/dev/null

# The decoy shares tier=api with the target, so "tier=api" is the wrong selector.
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
    matchLabels: {app: $APP, tier: api}
  template:
    metadata:
      labels: {app: $APP, tier: api}
    spec:
      containers:
      - name: api
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: metrics-exporter
  namespace: $NS
  labels: {app: metrics-exporter}
spec:
  replicas: 1
  selector:
    matchLabels: {app: metrics-exporter, tier: api}
  template:
    metadata:
      labels: {app: metrics-exporter, tier: api}
    spec:
      containers:
      - name: exporter
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
YAML
wait_deploy "$NS" "$APP" 180s
wait_deploy "$NS" metrics-exporter 180s
