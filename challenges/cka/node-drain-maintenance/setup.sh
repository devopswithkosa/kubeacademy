#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
CP=$(ka_controlplane)
[[ -n "$WORKER" && "$WORKER" != "$CP" ]] || { echo "this challenge needs a worker node"; exit 1; }

# Start from a schedulable worker (also undoes a previous attempt).
kubectl uncordon "$WORKER" >/dev/null
ensure_ns "$NS"

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: $REPLICAS
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            preference:
              matchExpressions:
              - key: kubernetes.io/hostname
                operator: In
                values: [$WORKER]
      containers:
      - name: app
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
        volumeMounts:
        - name: scratch
          mountPath: /var/cache/scratch
      volumes:
      - name: scratch
        emptyDir: {}
YAML
wait_deploy "$NS" "$APP" 180s

# A preference is not a guarantee: reschedule any Pod that didn't land on the worker.
for _ in 1 2 3; do
  off=$(kubectl -n "$NS" get pods -l "app=$APP" \
    -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.spec.nodeName}{"\n"}{end}' |
    awk -v w="$WORKER" '$2 != w { print $1 }')
  [[ -z "$off" ]] && break
  kubectl -n "$NS" delete pod $off --wait=true >/dev/null
  wait_deploy "$NS" "$APP" 180s
done
kubectl -n "$NS" get pods -l "app=$APP" -o wide
