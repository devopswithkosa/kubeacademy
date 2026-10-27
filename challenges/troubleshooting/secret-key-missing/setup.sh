#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# The Secret has a look-alike key (underscore instead of dash) with an old value,
# but not the key the Deployment asks for.
OLD_KEY="${SKEY//-/_}"
kubectl -n "$NS" create secret generic "$SECRET" \
  --from-literal=username=svc-"$APP" \
  --from-literal="$OLD_KEY"=old-value-rotated \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: 2
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "echo started as \$APP_USER; while true; do sleep 3600; done"]
        env:
        - name: APP_USER
          valueFrom:
            secretKeyRef: {name: $SECRET, key: username}
        - name: $ENV_VAR
          valueFrom:
            secretKeyRef: {name: $SECRET, key: $SKEY}
YAML
# Not waiting for the rollout: the Pods are meant to fail with CreateContainerConfigError.
