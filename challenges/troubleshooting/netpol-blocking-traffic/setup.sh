#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$FRONT_NS"
ensure_ns "$BACK_NS"

FROM_APP="$FRONTEND"; PORT=80
case "$BREAK" in
  label) FROM_APP="${SITE}-front-end" ;;   # the frontend Pods are labelled app=$FRONTEND
  *)     PORT=8080 ;;                      # nginx listens on 80
esac

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $BACKEND
  namespace: $BACK_NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $BACKEND}
  template:
    metadata:
      labels: {app: $BACKEND}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: $BACKEND
  namespace: $BACK_NS
spec:
  selector: {app: $BACKEND}
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $FRONTEND
  namespace: $FRONT_NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $FRONTEND}
  template:
    metadata:
      labels: {app: $FRONTEND}
    spec:
      containers:
      - name: curl
        image: curlimages/curl:8.10.1
        command: ["sh", "-c", "while true; do sleep 3600; done"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: $POLICY
  namespace: $BACK_NS
spec:
  podSelector:
    matchLabels:
      app: $BACKEND
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: $FRONT_NS
      podSelector:
        matchLabels:
          app: $FROM_APP
    ports:
    - protocol: TCP
      port: $PORT
YAML

# Re-run: only this one policy.
for p in $(kubectl -n "$BACK_NS" get networkpolicy -o name); do
  [[ "$p" == "networkpolicy.networking.k8s.io/$POLICY" ]] || kubectl -n "$BACK_NS" delete "$p" >/dev/null
done

wait_deploy "$BACK_NS" "$BACKEND"
wait_deploy "$FRONT_NS" "$FRONTEND"
