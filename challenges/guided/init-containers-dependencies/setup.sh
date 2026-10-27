#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=init-lab
ensure_ns "$NS"
# The app exits as soon as it can't reach http://db - it is expected to crash-loop.
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: app}
  template:
    metadata:
      labels: {app: app}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command:
        - sh
        - -c
        - |
          trap 'exit 0' TERM
          while true; do
            if wget -q -T 2 -O /dev/null http://db; then echo "db ok"; else echo "db unreachable - exiting"; exit 1; fi
            sleep 5
          done
YAML
