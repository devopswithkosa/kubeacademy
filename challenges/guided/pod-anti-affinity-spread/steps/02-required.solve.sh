#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=affinity-lab
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache
  namespace: affinity-lab
spec:
  replicas: 3
  selector:
    matchLabels: {app: cache}
  template:
    metadata:
      labels: {app: cache}
    spec:
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
          - topologyKey: kubernetes.io/hostname
            labelSelector:
              matchLabels:
                app: cache
      containers:
      - name: cache
        image: nginx:1.27-alpine
YAML
# Wait for 2 Running Pods and 1 Pending Pod.
for _ in $(seq 1 60); do
  phases=$(kubectl -n "$NS" get pods -l app=cache -o jsonpath="{.items[*].status.phase}")
  [[ $(grep -o Running <<<"$phases" | wc -l) -eq 2 && $(grep -o Pending <<<"$phases" | wc -l) -eq 1 ]] && break
  sleep 2
done
