#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=rbac-lab
ensure_ns "$NS"
kubectl -n "$NS" create configmap app-config --from-literal=mode=report \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl -n "$NS" create configmap db-config --from-literal=password=hunter2 \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl create clusterrolebinding rbac-lab-reporter-admin --clusterrole=cluster-admin \
  --serviceaccount="$NS:default" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: reporter}
  template:
    metadata:
      labels: {app: reporter}
    spec:
      containers:
      - name: reporter
        image: curlimages/curl:8.10.1
        command: ["sleep", "1000000"]
YAML
wait_deploy "$NS" reporter
