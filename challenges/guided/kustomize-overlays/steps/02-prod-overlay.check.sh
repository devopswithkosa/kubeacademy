#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=kustomize-lab
check    "Deployment prod-web exists"            kubectl -n "$NS" get deploy prod-web
check_eq "prod-web selects env=prod" prod       jp deploy/prod-web "$NS" '{.spec.selector.matchLabels.env}'
check_eq "prod-web has 3 replicas"   3          jp deploy/prod-web "$NS" '{.spec.replicas}'
check_eq "prod-web runs nginx:1.27.3-alpine" nginx:1.27.3-alpine \
  jp deploy/prod-web "$NS" '{.spec.template.spec.containers[0].image}'
check_eq "dev-web still runs nginx:1.27-alpine" nginx:1.27-alpine \
  jp deploy/dev-web "$NS" '{.spec.template.spec.containers[0].image}'
check    "prod-web rollout finished"             wait_deploy "$NS" prod-web 120s

checks_done
