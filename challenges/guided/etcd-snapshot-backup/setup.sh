#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=etcd-lab
ensure_ns "$NS"
kubectl -n "$NS" create configmap marker --from-literal=backup=please \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
