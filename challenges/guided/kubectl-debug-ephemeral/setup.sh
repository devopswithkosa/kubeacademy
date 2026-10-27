#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=debug-lab
ensure_ns "$NS"
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: $NS
  labels: {app: app}
spec:
  containers:
  - name: app
    image: registry.k8s.io/pause:3.10
YAML
kubectl -n "$NS" wait --for=condition=Ready pod/app --timeout=120s >/dev/null
