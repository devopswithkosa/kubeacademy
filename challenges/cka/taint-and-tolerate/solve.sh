#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
kubectl taint nodes "$WORKER" "$TAINT_KEY=$TAINT_VALUE:NoSchedule" --overwrite

kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: $POD
  namespace: $NS
spec:
  nodeSelector:
    kubernetes.io/hostname: $WORKER
  tolerations:
  - key: $TAINT_KEY
    operator: Equal
    value: $TAINT_VALUE
    effect: NoSchedule
  containers:
  - name: $POD
    image: nginx:1.27-alpine
YAML
kubectl -n "$NS" wait --for=condition=Ready "pod/$POD" --timeout=120s
kubectl -n "$NS" get pod "$POD" -o wide
