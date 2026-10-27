#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

POD_IP=$(kubectl -n "$NS" get pod "$POD" -o jsonpath='{.status.podIP}')
kubectl -n "$NS" run dns-test --image=busybox:1.36 --restart=Never -- sleep 300
kubectl -n "$NS" wait --for=condition=Ready pod/dns-test --timeout=120s

mkdir -p "$OUT_DIR"
kubectl -n "$NS" exec dns-test -- nslookup "$SVC.$NS.svc.cluster.local" > "$SVC_FILE" || true
kubectl -n "$NS" exec dns-test -- nslookup "${POD_IP//./-}.$NS.pod.cluster.local" > "$POD_FILE" || true
cat "$SVC_FILE" "$POD_FILE"

kubectl -n "$NS" delete pod dns-test --wait=false
