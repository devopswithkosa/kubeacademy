#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=netpol-lab
MON=netpol-lab-mon
ensure_ns "$NS"
ensure_ns "$MON"
kubectl -n "$NS" delete networkpolicy --all >/dev/null 2>&1 || true
kubectl -n "$MON" delete networkpolicy --all >/dev/null 2>&1 || true

client_pod() {   # <namespace> <name> <app-label>
  cat <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: $2
  namespace: $1
  labels: {app: $3}
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: curl
    image: curlimages/curl:8.10.1
    command: ["sleep", "1000000"]
---
YAML
}

{
  client_pod "$NS" intruder intruder
  client_pod "$NS" fake-prober prober
  client_pod "$MON" prober prober
  cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: backend}
  template:
    metadata:
      labels: {app: backend}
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
  name: backend
  namespace: $NS
spec:
  selector: {app: backend}
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: frontend}
  template:
    metadata:
      labels: {app: frontend}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: curl
        image: curlimages/curl:8.10.1
        command: ["sleep", "1000000"]
YAML
} | kubectl apply -f -

wait_deploy "$NS" backend
wait_deploy "$NS" frontend
kubectl -n "$NS" wait --for=condition=Ready pod/intruder pod/fake-prober --timeout=120s >/dev/null
kubectl -n "$MON" wait --for=condition=Ready pod/prober --timeout=120s >/dev/null
