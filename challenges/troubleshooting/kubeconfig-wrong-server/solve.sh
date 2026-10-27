#!/usr/bin/env bash
set -euo pipefail
export KUBECONFIG=/etc/kubernetes/admin.conf
source "${KA_LIB:?run via ./lab}/k8s.sh"

KCFG=$(cat "$KA_STATE/kcfg-path" 2>/dev/null || echo "$HOME/.kube/config")
uk() { command kubectl --kubeconfig "$KCFG" "$@"; }

cluster=$(uk config view --minify -o jsonpath='{.clusters[0].name}')
server=$(uk config view --minify -o jsonpath='{.clusters[0].cluster.server}')

# Right port, and embed the real cluster CA.
uk config set-cluster "$cluster" --server="${server%:*}:6443" \
  --certificate-authority=/etc/kubernetes/pki/ca.crt --embed-certs=true >/dev/null

for _ in $(seq 1 12); do uk --request-timeout=10s get nodes >/dev/null 2>&1 && break; sleep 5; done
uk --request-timeout=10s get nodes >/dev/null
