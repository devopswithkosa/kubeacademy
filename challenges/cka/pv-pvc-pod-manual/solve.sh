#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: v1
kind: PersistentVolume
metadata:
  name: $PV
spec:
  capacity:
    storage: $SIZE
  accessModes: [$ACCESS_MODE]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: $SC_NAME
  hostPath:
    path: $HOST_DIR
    type: DirectoryOrCreate
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: $PVC
  namespace: $NS
spec:
  accessModes: [$ACCESS_MODE]
  storageClassName: $SC_NAME
  resources:
    requests:
      storage: $SIZE
---
apiVersion: v1
kind: Pod
metadata:
  name: $POD
  namespace: $NS
spec:
  containers:
  - name: app
    image: nginx:1.27-alpine
    volumeMounts:
    - name: data
      mountPath: $MOUNT
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: $PVC
YAML
kubectl -n "$NS" wait --for=condition=Ready "pod/$POD" --timeout=120s
kubectl -n "$NS" exec "$POD" -- sh -c "echo '$FILE_TEXT' > '$MOUNT/$FILE_NAME'"
