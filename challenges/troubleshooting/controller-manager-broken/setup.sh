#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-controller-manager.yaml
BACKUP="$KA_STATE/kube-controller-manager.yaml"
[[ -f "$MANIFEST" ]] || { echo "run this on the control plane node ($MANIFEST not found)"; exit 1; }

healthz() { curl -sk --max-time 3 https://127.0.0.1:10257/healthz 2>/dev/null | grep -qx ok; }

# Pristine copy for restore.sh (first run only, so a re-run never saves a broken copy).
[[ -f "$BACKUP" ]] || as_root cp "$MANIFEST" "$BACKUP"

# Build the broken manifest outside the manifests folder (the kubelet reads every file there).
case "$BREAK" in
  kubeconfig) sed -E 's#^([[:space:]]*- --kubeconfig=)/etc/kubernetes/controller-manager\.conf[[:space:]]*$#\1/etc/kubernetes/controller-manager.cfg#' ;;
  *)          sed -E 's#^([[:space:]]*- )kube-controller-manager[[:space:]]*$#\1kube-controller-manger#' ;;
esac < "$BACKUP" > "$KA_STATE/broken.yaml"
if cmp -s "$BACKUP" "$KA_STATE/broken.yaml"; then
  echo "unexpected kube-controller-manager manifest layout; nothing changed"; exit 1
fi

ensure_ns "$NS"
# Re-run: the app must be created while the controller manager is down.
kubectl -n "$NS" delete deployment "$APP" --ignore-not-found --wait=true >/dev/null
kubectl -n "$NS" delete replicaset,pod -l app="$APP" --ignore-not-found --wait=false >/dev/null

as_root cp "$KA_STATE/broken.yaml" "$MANIFEST"
echo "kube-controller-manager manifest changed; waiting for it to go down..."

fails=0
for _ in $(seq 1 40); do
  if healthz; then fails=0; else fails=$(( fails + 1 )); (( fails >= 3 )) && break; fi
  sleep 5
done
(( fails >= 3 )) || echo "warning: kube-controller-manager still answers /healthz"

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: $REPLICAS
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      containers:
      - name: app
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        resources:
          requests: {cpu: 10m, memory: 16Mi}
YAML
echo "Deployment $APP created in $NS (no ReplicaSet will appear)"
