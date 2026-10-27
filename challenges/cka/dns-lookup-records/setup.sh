#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: $POD
  namespace: $NS
  labels: {app: $POD}
spec:
  containers:
  - name: web
    image: nginx:1.27-alpine
    ports:
    - containerPort: 80
    resources:
      requests: {cpu: 10m, memory: 16Mi}
---
apiVersion: v1
kind: Service
metadata:
  name: $SVC
  namespace: $NS
spec:
  selector: {app: $POD}
  ports:
  - port: 80
    targetPort: 80
YAML

as_root mkdir -p "$OUT_DIR"
as_root rm -f "$SVC_FILE" "$POD_FILE"
kubectl -n "$NS" wait --for=condition=Ready "pod/$POD" --timeout=120s >/dev/null
