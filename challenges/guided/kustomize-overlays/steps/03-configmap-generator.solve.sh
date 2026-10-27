#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

cat > ~/kustomize-lab/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namePrefix: prod-
labels:
- pairs:
    env: prod
  includeSelectors: true
replicas:
- name: web
  count: 3
images:
- name: nginx
  newTag: 1.27.3-alpine
configMapGenerator:
- name: web-config
  behavior: merge
  literals:
  - LOG_LEVEL=warn
YAML
kubectl apply -k ~/kustomize-lab/overlays/prod
wait_deploy kustomize-lab prod-web 180s
