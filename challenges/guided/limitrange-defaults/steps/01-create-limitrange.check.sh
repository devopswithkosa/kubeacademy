#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=limits-lab
L='{.spec.limits[?(@.type=="Container")]'
v() { jp limitrange/container-defaults "$NS" "$L.$1}"; }
check    "LimitRange container-defaults exists" kubectl -n "$NS" get limitrange container-defaults
check_sh "defaultRequest cpu 100m"   '[[ $(to_millicores "$(v defaultRequest.cpu)") == 100 ]]'
check_sh "defaultRequest memory 64Mi" '[[ $(to_mebibytes "$(v defaultRequest.memory)") == 64 ]]'
check_sh "default limit cpu 200m"    '[[ $(to_millicores "$(v default.cpu)") == 200 ]]'
check_sh "default limit memory 128Mi" '[[ $(to_mebibytes "$(v default.memory)") == 128 ]]'
check_sh "max cpu 500m"              '[[ $(to_millicores "$(v max.cpu)") == 500 ]]'
check_sh "max memory 256Mi"          '[[ $(to_mebibytes "$(v max.memory)") == 256 ]]'

checks_done
