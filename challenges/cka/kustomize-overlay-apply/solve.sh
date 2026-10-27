#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

OVERLAY="$HOME/kustomize/$APP/overlays/prod"
mkdir -p "$OVERLAY"
cat > "$OVERLAY/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namespace: $NS
namePrefix: prod-
labels:
- pairs:
    env: prod
  includeSelectors: true
replicas:
- name: $APP
  count: $REPLICAS
images:
- name: nginx
  newTag: "$TAG"
YAML

ensure_ns "$NS"
kubectl apply -k "$OVERLAY"
wait_deploy "$NS" "prod-$APP" 180s
