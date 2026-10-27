#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

kubectl apply -f - <<YAML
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
      - name: $DEPLOY
        image: $BAD_IMAGE
        ports:
        - containerPort: 80
YAML
# Don't wait: the Pods are meant to fail pulling the image.
