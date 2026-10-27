#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=hpa-lab
kubectl -n "$NS" run load --image=busybox:1.36 --restart=Never -- \
  /bin/sh -c "while true; do wget -q -O- http://web >/dev/null; done"
kubectl -n "$NS" wait --for=condition=Ready pod/load --timeout=120s
# Wait for the HPA to scale up (start a second generator if it is slow to react).
for i in $(seq 1 60); do
  n=$(kubectl -n "$NS" get hpa web -o jsonpath='{.status.desiredReplicas}')
  (( ${n:-0} > 1 )) && exit 0
  if (( i == 18 )) && ! kubectl -n "$NS" get pod load2 >/dev/null 2>&1; then
    kubectl -n "$NS" run load2 --image=busybox:1.36 --restart=Never -- \
      /bin/sh -c "while true; do wget -q -O- http://web >/dev/null; done"
  fi
  sleep 5
done
echo "HPA did not scale up" >&2; exit 1
