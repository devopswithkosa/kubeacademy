#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=kustomize-lab
cm_of() { jp "deploy/$1" "$NS" '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}'; }

check_match "prod-web references prod-web-config-<hash>" '^prod-web-config-[a-z0-9]+$' cm_of prod-web
check_sh "That ConfigMap has LOG_LEVEL=warn" '
  [[ "$(jp "cm/$(cm_of prod-web)" "$NS" "{.data.LOG_LEVEL}")" == warn ]]
'
check_sh "dev keeps LOG_LEVEL=info" '
  [[ "$(jp "cm/$(cm_of dev-web)" "$NS" "{.data.LOG_LEVEL}")" == info ]]
'
check    "prod-web rolled out the new config"   wait_deploy "$NS" prod-web 120s

checks_done
