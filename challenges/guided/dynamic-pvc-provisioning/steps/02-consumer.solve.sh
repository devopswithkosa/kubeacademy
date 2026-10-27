#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: writer
  namespace: pvc-lab
spec:
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh", "-c", "echo hello > /data/hello.txt; sleep 3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: data
YAML
kubectl -n pvc-lab wait --for=condition=Ready pod/writer --timeout=180s
kubectl -n pvc-lab wait --for=jsonpath='{.status.phase}'=Bound pvc/data --timeout=60s
