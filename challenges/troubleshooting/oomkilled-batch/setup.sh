#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# Each "batch" is dd reading BATCH_MB MiB from /dev/zero into a single buffer of that size:
# the pages are really written, so the container's memory usage briefly hits ~BATCH_MB MiB.
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOY
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $DEPLOY}
  template:
    metadata:
      labels: {app: $DEPLOY}
    spec:
      containers:
      - name: $DEPLOY
        image: busybox:1.36
        command:
        - sh
        - -c
        - "$BATCH_CMD"
        resources:
          requests:
            memory: 16Mi
          limits:
            memory: $OLD_LIMIT
YAML
# Don't wait: the container is meant to be OOMKilled.
