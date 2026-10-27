#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=svc-lab
ensure_ns "$NS"
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: $NS
spec:
  replicas: 3
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  namespace: $NS
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: client
    image: busybox:1.36
    command: ["sleep", "infinity"]
YAML
wait_deploy "$NS" web
kubectl -n "$NS" wait --for=condition=Ready pod/client --timeout=120s >/dev/null
