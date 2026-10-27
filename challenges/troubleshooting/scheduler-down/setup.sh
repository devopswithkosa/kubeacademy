#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-scheduler.yaml
BACKUP="$KA_STATE/kube-scheduler.yaml"
[[ -f "$MANIFEST" ]] || { echo "run this on the control plane node ($MANIFEST not found)"; exit 1; }

healthz() { curl -sk --max-time 3 https://127.0.0.1:10259/healthz 2>/dev/null | grep -qx ok; }

# Pristine copy for restore.sh (first run only, so a re-run never saves a broken copy).
[[ -f "$BACKUP" ]] || as_root cp "$MANIFEST" "$BACKUP"

# Build the broken manifest outside the manifests folder (the kubelet reads every file there).
case "$BREAK" in
  kubeconfig) sed -E 's#^([[:space:]]*- --kubeconfig=)/etc/kubernetes/scheduler\.conf[[:space:]]*$#\1/etc/kubernetes/schedular.conf#' ;;
  *)          sed -E 's#^([[:space:]]*- )kube-scheduler[[:space:]]*$#\1kube-schedular#' ;;
esac < "$BACKUP" > "$KA_STATE/broken.yaml"
if cmp -s "$BACKUP" "$KA_STATE/broken.yaml"; then
  echo "unexpected kube-scheduler manifest layout; nothing changed"; exit 1
fi

ensure_ns "$NS"
# Re-run: the app must be created while the scheduler is down.
kubectl -n "$NS" delete deployment "$APP" --ignore-not-found --wait=true >/dev/null

as_root cp "$KA_STATE/broken.yaml" "$MANIFEST"
echo "kube-scheduler manifest changed; waiting for the scheduler to go down..."

# The kubelet notices the change within ~20s and replaces the Pod; wait until healthz fails
# three times in a row so the app below really is created without a scheduler.
fails=0
for _ in $(seq 1 40); do
  if healthz; then fails=0; else fails=$(( fails + 1 )); (( fails >= 3 )) && break; fi
  sleep 5
done
(( fails >= 3 )) || echo "warning: kube-scheduler still answers /healthz"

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
echo "Deployment $APP created in $NS (its Pods stay Pending)"
