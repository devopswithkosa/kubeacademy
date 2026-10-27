#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=ingress-lab
ingress_get() {
  local ip port
  ip=$(ka_node_ip "$(ka_worker)")
  port=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
  curl -s -m 5 -H "Host: apps.lab.local" "http://$ip:$port$1"
}

check_match "Ingress apps routes to app2" '(^| )app2( |$)' \
  jp ingress/apps "$NS" '{.spec.rules[*].http.paths[*].backend.service.name}'
check_sh "/app2 is served by app2" '
  for i in $(seq 1 10); do ingress_get /app2 | grep -q "^app2 " && exit 0; sleep 3; done; exit 1
'
check_sh "/app1 is still served by app1" 'ingress_get /app1 | grep -q "^app1 "'

checks_done
