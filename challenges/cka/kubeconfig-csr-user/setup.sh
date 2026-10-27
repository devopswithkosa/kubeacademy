#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
kubectl run demo-pod -n "$NS" --image=nginx:1.27-alpine --restart=Never \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl -n "$NS" create secret generic app-credentials --from-literal=password=s3cr3t \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null

# Start clean on a re-run.
kubectl delete csr "$KUSER" --ignore-not-found >/dev/null
kubectl -n "$NS" delete role "$ROLE" --ignore-not-found >/dev/null
for f in "$KUSER.key" "$KUSER.csr" "$KUSER.crt" "$KUBECONFIG_FILE"; do
  rm -f "${HOME:?}/${f:?}"
done
