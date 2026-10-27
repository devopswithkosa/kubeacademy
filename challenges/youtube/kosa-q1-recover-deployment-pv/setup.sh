#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST="$HOME/mariadb-deploy.yaml"

ensure_ns "$NS"

# Bind the PV to the same class a PVC without storageClassName would get.
SC=$(kubectl get storageclass \
  -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{"\n"}{end}' \
  2>/dev/null | head -1)
SC="${SC:-local-path}"

# Re-runs: start from a clean claim/deployment.
kubectl -n "$NS" delete deployment "$DB" --ignore-not-found >/dev/null
kubectl -n "$NS" delete pvc "$DB" --ignore-not-found --timeout=60s >/dev/null || true

kubectl apply -f - <<YAML >/dev/null
apiVersion: v1
kind: PersistentVolume
metadata:
  name: $PV
  labels: {app: $DB}
spec:
  capacity:
    storage: $SIZE
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: $SC
  hostPath:
    path: /mnt/data/$NS
    type: DirectoryOrCreate
YAML

# Simulate the original claim: bind it, then "accidentally" delete it.
# With Retain the PV goes to Released and keeps a stale claimRef.
if [[ -z "$(kubectl get pv "$PV" -o jsonpath='{.spec.claimRef.name}' 2>/dev/null)" ]]; then
  kubectl apply -f - <<YAML >/dev/null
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
  for _ in $(seq 1 15); do
    [[ "$(kubectl -n "$NS" get pvc "$DB" -o jsonpath='{.status.phase}' 2>/dev/null)" == Bound ]] && break
    sleep 2
  done
  kubectl -n "$NS" delete pvc "$DB" --ignore-not-found --timeout=60s >/dev/null || true
fi

# An administrator then cleared the stale claimRef so the PV is Available again.
if [[ -n "$(kubectl get pv "$PV" -o jsonpath='{.spec.claimRef}' 2>/dev/null)" ]]; then
  kubectl patch pv "$PV" --type=json -p='[{"op":"remove","path":"/spec/claimRef"}]' >/dev/null
fi
for _ in $(seq 1 15); do
  [[ "$(kubectl get pv "$PV" -o jsonpath='{.status.phase}')" == Available ]] && break
  sleep 2
done

cat > "$MANIFEST" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DB
  namespace: $NS
  labels:
    app: $DB
spec:
  replicas: 1
  selector:
    matchLabels:
      app: $DB
  template:
    metadata:
      labels:
        app: $DB
    spec:
      containers:
      - name: mariadb
        image: mariadb:11.4
        env:
        - name: MARIADB_ROOT_PASSWORD
          value: $NS-root
        ports:
        - containerPort: 3306
        volumeMounts:
        - name: data
          mountPath: /var/lib/mysql
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: ""
YAML

echo "PV $PV (class $SC) is Available; manifest written to $MANIFEST"
