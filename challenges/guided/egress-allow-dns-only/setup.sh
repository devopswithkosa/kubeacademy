#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=egress-lab
ensure_ns "$NS"
kubectl -n "$NS" delete networkpolicy --all >/dev/null 2>&1 || true

web() {   # <name>
  cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $1
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $1}
  template:
    metadata:
      labels: {app: $1}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: $1
  namespace: $NS
spec:
  selector: {app: $1}
  ports:
  - port: 80
    targetPort: 80
---
YAML
}

{
  web backend
  web other
  cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: client
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: client}
  template:
    metadata:
      labels: {app: client}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: client
        image: busybox:1.36
        command: ["sleep", "1000000"]
YAML
} | kubectl apply -f -

for d in backend other client; do wait_deploy "$NS" "$d"; done
