#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

kubectl apply -f - <<YAML >/dev/null
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: batch-low
value: $LOW
globalDefault: false
description: "Overnight batch jobs"
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: $TOP_PC
value: $TOP
globalDefault: false
description: "Customer-facing services"
YAML

# Replace so a re-run drops a priorityClassName set in an earlier attempt.
kubectl -n "$NS" delete deployment report-generator --ignore-not-found >/dev/null
kubectl apply -f - <<YAML >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-generator
  namespace: $NS
  labels: {app: report-generator}
spec:
  replicas: 1
  selector:
    matchLabels: {app: report-generator}
  template:
    metadata:
      labels: {app: report-generator}
    spec:
      containers:
      - name: generator
        image: busybox:1.36
        command: ["sh", "-c", "trap 'exit 0' TERM; while true; do echo generating report; sleep 5; done"]
YAML
wait_deploy "$NS" report-generator
