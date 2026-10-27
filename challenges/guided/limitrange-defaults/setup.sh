#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=limits-lab
ensure_ns "$NS"
kubectl -n "$NS" delete limitrange --all >/dev/null 2>&1 || true
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: legacy
  namespace: $NS
spec:
  containers:
  - name: legacy
    image: nginx:1.27-alpine
YAML
kubectl -n "$NS" wait --for=condition=Ready pod/legacy --timeout=120s >/dev/null
