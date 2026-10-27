#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=kustomize-lab
check    "~/kustomize-lab/overlays/dev/kustomization.yaml exists" \
  test -f "$HOME/kustomize-lab/overlays/dev/kustomization.yaml"
check    "Deployment dev-web exists"                 kubectl -n "$NS" get deploy dev-web
check_eq "dev-web selects env=dev"  dev             jp deploy/dev-web "$NS" '{.spec.selector.matchLabels.env}'
check_eq "Service dev-web selects env=dev" dev      jp svc/dev-web "$NS" '{.spec.selector.env}'
check_match "dev-web uses a hashed ConfigMap dev-web-config-<hash>" '^dev-web-config-[a-z0-9]+$' \
  jp deploy/dev-web "$NS" '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}'
check    "dev-web rollout finished"                  wait_deploy "$NS" dev-web 90s

checks_done
