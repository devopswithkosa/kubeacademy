#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=caps-lab
ensure_ns "$NS"
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: $NS
spec:
  replicas: 1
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
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: legacy}
  template:
    metadata:
      labels: {app: legacy}
    spec:
      containers:
      - name: legacy
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo legacy ok > /www/index.html && exec httpd -f -p 80 -h /www"]
        ports:
        - containerPort: 80
YAML
wait_deploy "$NS" web
wait_deploy "$NS" legacy
