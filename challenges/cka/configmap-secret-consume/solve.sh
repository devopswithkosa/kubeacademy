#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" create configmap "$CM" \
  --from-literal=LOG_LEVEL="$LOG_LEVEL" --from-literal=APP_MODE="$APP_MODE" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" create secret generic "$SECRET" --from-literal=password="$SECRET_VALUE" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: $POD
  namespace: $NS
spec:
  containers:
  - name: app
    image: nginx:1.27-alpine
    env:
    - name: $ENVNAME
      valueFrom:
        configMapKeyRef:
          name: $CM
          key: LOG_LEVEL
    volumeMounts:
    - name: secret-vol
      mountPath: $SECRET_MOUNT
      readOnly: true
    - name: config-vol
      mountPath: $CONFIG_MOUNT
  volumes:
  - name: secret-vol
    secret:
      secretName: $SECRET
  - name: config-vol
    configMap:
      name: $CM
YAML
kubectl -n "$NS" wait --for=condition=Ready "pod/$POD" --timeout=120s
