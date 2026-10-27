#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

mkdir -p ~/kustomize-lab/overlays/dev
cat > ~/kustomize-lab/overlays/dev/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namePrefix: dev-
labels:
- pairs:
    env: dev
  includeSelectors: true
YAML
kubectl apply -k ~/kustomize-lab/overlays/dev
wait_deploy kustomize-lab dev-web 120s
