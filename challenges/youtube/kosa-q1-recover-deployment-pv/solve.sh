#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

SC=$(kubectl get pv "$PV" -o jsonpath='{.spec.storageClassName}')

kubectl apply -f - <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: $DB
  namespace: $NS
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: $SC
  volumeName: $PV
  resources:
    requests:
      storage: $SIZE
YAML

sed -i "s/claimName: \"\"/claimName: $DB/" "$HOME/mariadb-deploy.yaml"
kubectl apply -f "$HOME/mariadb-deploy.yaml"

for _ in $(seq 1 30); do
  [[ "$(kubectl -n "$NS" get pvc "$DB" -o jsonpath='{.status.phase}')" == Bound ]] && break
  sleep 2
done
# mariadb:11.4 is a few hundred MB; allow time for the first pull.
kubectl -n "$NS" rollout status deploy "$DB" --timeout=400s
kubectl -n "$NS" wait --for=condition=Ready pod -l "app=$DB" --timeout=120s
kubectl -n "$NS" get pvc,pods
