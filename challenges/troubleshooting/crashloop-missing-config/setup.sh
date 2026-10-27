#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

kubectl apply -f - <<YAML
apiVersion: v1
kind: ConfigMap
metadata:
  name: $CM
  namespace: $NS
data:
  $CM_KEY: |
    queue=$NS
    batch_size=25
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $DEPLOY
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels: {app: $DEPLOY}
  template:
    metadata:
      labels: {app: $DEPLOY}
    spec:
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "cat $MOUNT/$CONF_FILE && echo worker started && sleep 3600"]
        readinessProbe:
          exec:
            command: ["test", "-f", "$MOUNT/$CONF_FILE"]
          periodSeconds: 5
        volumeMounts:
        - name: config
          mountPath: $MOUNT
      volumes:
      - name: config
        configMap:
          name: $CM
YAML
