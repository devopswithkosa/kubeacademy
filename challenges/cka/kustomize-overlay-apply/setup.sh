#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ROOT="$HOME/kustomize/$APP"
BASE="$ROOT/base"

# Start clean on a re-run.
kubectl delete namespace "$NS" --ignore-not-found --wait=true --timeout=120s >/dev/null 2>&1 || true
rm -rf "${HOME:?}/kustomize/${APP:?}"
mkdir -p "$BASE"

cat > "$BASE/deployment.yaml" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  labels:
    app: $APP
spec:
  replicas: 1
  selector:
    matchLabels:
      app: $APP
  template:
    metadata:
      labels:
        app: $APP
    spec:
      containers:
      - name: web
        image: nginx:$BASE_TAG
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 10m
            memory: 16Mi
YAML

cat > "$BASE/service.yaml" <<YAML
apiVersion: v1
kind: Service
metadata:
  name: $APP
  labels:
    app: $APP
spec:
  selector:
    app: $APP
  ports:
  - port: 80
    targetPort: 80
YAML

cat > "$BASE/kustomization.yaml" <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
YAML

kubectl kustomize "$BASE" >/dev/null
( cd "$BASE" && sha256sum deployment.yaml service.yaml kustomization.yaml ) > "$KA_STATE/base.sha256"
echo "base written to $BASE"
