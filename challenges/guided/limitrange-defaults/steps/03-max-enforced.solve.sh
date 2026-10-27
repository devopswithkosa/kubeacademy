#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n limits-lab apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: greedy
spec:
  containers:
  - name: greedy
    image: nginx:1.27-alpine
    resources:
      limits:
        cpu: 500m
        memory: 256Mi
YAML
kubectl -n limits-lab wait --for=condition=Ready pod/greedy --timeout=120s
