#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# Re-run: start again from a template without ports and no Service.
kubectl -n "$NS" delete svc "$SVC" --ignore-not-found >/dev/null
if [[ -n "$(kubectl -n "$NS" get deploy "$DEPLOY" -o jsonpath='{.spec.template.spec.containers[0].ports}' 2>/dev/null)" ]]; then
  kubectl -n "$NS" delete deploy "$DEPLOY" --wait=true >/dev/null
fi

kubectl apply -f - >/dev/null <<YAML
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
      - name: nginx
        image: nginx:1.27-alpine
YAML
wait_deploy "$NS" "$DEPLOY"
