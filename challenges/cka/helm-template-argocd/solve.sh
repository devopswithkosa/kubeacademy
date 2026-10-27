#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

helm repo add argocd https://argoproj.github.io/argo-helm --force-update
helm repo update argocd
kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -

helm template argocd argocd/argo-cd --version 7.7.3 \
  --namespace "$NS" --set crds.install=false > "$HOME/$OUT_FILE"

echo "CRDs rendered: $(grep -c '^kind: CustomResourceDefinition' "$HOME/$OUT_FILE" || true)"
