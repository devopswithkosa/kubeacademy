#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: ramdisk
  namespace: emptydir-lab
spec:
  volumes:
  - name: cache
    emptyDir:
      medium: Memory
      sizeLimit: 64Mi
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: cache
      mountPath: /cache
YAML
kubectl -n emptydir-lab wait --for=condition=Ready pod/ramdisk --timeout=180s
