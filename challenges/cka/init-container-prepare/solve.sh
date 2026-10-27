#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: $APP
  namespace: $NS
spec:
  initContainers:
  - name: $INIT_NAME
    image: busybox:1.36
    command: ["sh", "-c", "echo '$CONTENT' > /work/index.html"]
    volumeMounts:
    - name: content
      mountPath: /work
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    ports:
    - containerPort: 80
    volumeMounts:
    - name: content
      mountPath: $WEB_ROOT
  volumes:
  - name: content
    emptyDir: {}
YAML
kubectl -n "$NS" wait --for=condition=Ready "pod/$APP" --timeout=120s
