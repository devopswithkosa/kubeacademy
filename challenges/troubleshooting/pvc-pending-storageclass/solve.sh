#!/usr/bin/env bash
# Reference solution: recreate the claim with the default StorageClass (storageClassName is immutable).
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

sc=$(default_storageclass)
[[ -n "$sc" ]] || { echo "no default StorageClass" >&2; exit 1; }

kubectl -n "$NS" scale deploy "$DEPLOY" --replicas=0 >/dev/null
kubectl -n "$NS" wait --for=delete pod -l "app=$DEPLOY" --timeout=90s >/dev/null 2>&1 || true
kubectl -n "$NS" delete pvc "$PVC" --timeout=90s >/dev/null

kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: $PVC
  namespace: $NS
spec:
  storageClassName: $sc
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: $SIZE
YAML

kubectl -n "$NS" scale deploy "$DEPLOY" --replicas=1 >/dev/null
wait_deploy "$NS" "$DEPLOY" 240s
for _ in $(seq 1 24); do
  [[ "$(kubectl -n "$NS" get pvc "$PVC" -o jsonpath='{.status.phase}')" == Bound ]] && exit 0
  sleep 5
done
echo "PVC $PVC is not Bound" >&2
exit 1
