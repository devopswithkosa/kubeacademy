#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=ingress-lab
# GET a path through the ingress controller's NodePort with the lab's Host header.
ingress_get() {
  local ip port
  ip=$(ka_node_ip "$(ka_worker)")
  port=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
  curl -s -m 5 -H "Host: apps.lab.local" "http://$ip:$port$1"
}

check    "Ingress apps exists"                kubectl -n "$NS" get ingress apps
check_eq "ingressClassName is nginx" nginx    jp ingress/apps "$NS" '{.spec.ingressClassName}'
check_match "Host apps.lab.local is used" 'apps\.lab\.local' jp ingress/apps "$NS" '{.spec.rules[*].host}'
check_sh "/app1 is served by app1" '
  for i in $(seq 1 10); do ingress_get /app1 | grep -q "^app1 " && exit 0; sleep 3; done; exit 1
'

checks_done
