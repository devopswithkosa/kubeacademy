#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=ingress-lab
ingress_code() {
  local ip port
  ip=$(ka_node_ip "$(ka_worker)")
  port=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
  curl -s -m 5 -o /dev/null -w '%{http_code}' -H "Host: apps.lab.local" "http://$ip:$port$1"
}
ingress_get() {
  local ip port
  ip=$(ka_node_ip "$(ka_worker)")
  port=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
  curl -s -m 5 -H "Host: apps.lab.local" "http://$ip:$port$1"
}

check_eq "/version uses pathType Exact" Exact \
  jp ingress/apps "$NS" '{.spec.rules[*].http.paths[?(@.path=="/version")].pathType}'
check_sh "/version is served by app2" '
  for i in $(seq 1 10); do ingress_get /version | grep -q "^app2 " && exit 0; sleep 3; done; exit 1
'
check_eq "/version/x returns 404" 404 ingress_code /version/x
check_sh "/app1 and /app2 still work" 'ingress_get /app1 | grep -q "^app1 " && ingress_get /app2 | grep -q "^app2 "'

checks_done
