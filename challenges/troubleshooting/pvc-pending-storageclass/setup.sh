#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

default_sc=$(default_storageclass)
[[ -n "$default_sc" ]] || echo "warning: this cluster has no default StorageClass; the challenge needs one (e.g. local-path)"

# Re-runs: storageClassName is immutable, so drop a claim that was already fixed.
if kubectl -n "$NS" get pvc "$PVC" >/dev/null 2>&1 &&
   [[ "$(kubectl -n "$NS" get pvc "$PVC" -o jsonpath='{.spec.storageClassName}')" != "$BAD_SC" ]]; then
  kubectl -n "$NS" delete deploy "$DEPLOY" --ignore-not-found --timeout=60s >/dev/null || true
  kubectl -n "$NS" delete pvc "$PVC" --ignore-not-found --timeout=60s >/dev/null || true
fi

kubectl apply -f - <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: $PVC
  namespace: $NS
spec:
  storageClassName: $BAD_SC
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: $SIZE
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOY
  namespace: $NS
spec:
  replicas: 1
  strategy:
    type: Recreate
  selector:
    matchLabels: {app: $DEPLOY}
  template:
    metadata:
      labels: {app: $DEPLOY}
    spec:
      containers:
      - name: db
        image: busybox:1.36
        command: ["sh", "-c", "echo '$DEPLOY ready' | tee /var/lib/db/READY && sleep 3600"]
        readinessProbe:
          exec:
            command: ["test", "-f", "/var/lib/db/READY"]
          periodSeconds: 5
        volumeMounts:
        - name: data
          mountPath: /var/lib/db
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: $PVC
YAML
# Don't wait: the Pod is meant to stay Pending.
