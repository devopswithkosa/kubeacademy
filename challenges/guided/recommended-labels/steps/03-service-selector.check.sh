#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=labels-lab
check    "Service shop-api exists"            kubectl -n "$NS" get svc shop-api
check_eq "Selects app.kubernetes.io/name=backend" backend jp svc/shop-api "$NS" '{.spec.selector.app\.kubernetes\.io/name}'
check_eq "Selects app.kubernetes.io/part-of=shop" shop    jp svc/shop-api "$NS" '{.spec.selector.app\.kubernetes\.io/part-of}'
check_eq "Does not select on the old app label"   ""      jp svc/shop-api "$NS" '{.spec.selector.app}'
check_eq "Port is 80"                             80      jp svc/shop-api "$NS" '{.spec.ports[0].port}'
check_sh "shop-api has 2 endpoints" '
  [[ $(kubectl -n "$NS" get endpointslices -l kubernetes.io/service-name=shop-api \
       -o jsonpath="{.items[*].endpoints[*].addresses[0]}" | wc -w) -eq 2 ]]
'

checks_done
