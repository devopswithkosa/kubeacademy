#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=priority-lab
WORKER=$(ka_worker)
echo "$WORKER" > "$KA_STATE/slot-node"

# Advertise 2 units of a fake extended resource on the worker (docs: "Advertise Extended Resources for a Node").
kubectl patch node "$WORKER" --subresource=status --type=json \
  -p='[{"op":"add","path":"/status/capacity/kubeacademy.io~1slot","value":"2"}]' >/dev/null
for _ in $(seq 1 30); do
  [[ "$(kubectl get node "$WORKER" -o jsonpath='{.status.allocatable.kubeacademy\.io/slot}')" == 2 ]] && break
  sleep 2
done

ensure_ns "$NS"
for app in batch payments; do
  replicas=1; [[ $app == batch ]] && replicas=2
  kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $app
  namespace: $NS
spec:
  replicas: $replicas
  selector:
    matchLabels: {app: $app}
  template:
    metadata:
      labels: {app: $app}
    spec:
      terminationGracePeriodSeconds: 5
      containers:
      - name: $app
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
          limits: {memory: 64Mi, kubeacademy.io/slot: "1"}
YAML
  # batch must grab the slots first so payments is the one left Pending
  [[ $app == batch ]] && wait_deploy "$NS" batch 120s
done
true
