#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: shared
  namespace: emptydir-lab
spec:
  volumes:
  - name: html
    emptyDir: {}
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date > /data/index.html; sleep 5; done"]
    volumeMounts:
    - name: html
      mountPath: /data
  - name: web
    image: nginx:1.27-alpine
    volumeMounts:
    - name: html
      mountPath: /usr/share/nginx/html
YAML
kubectl -n emptydir-lab wait --for=condition=Ready pod/shared --timeout=180s
