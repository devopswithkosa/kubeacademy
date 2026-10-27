#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=ingress-lab
ingress_get() {
  local ip port
  ip=$(ka_node_ip "$(ka_worker)")
  port=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
  curl -s -m 5 -H "Host: apps.lab.local" "http://$ip:$port$1"
}
# wait_route <path> <app>: wait until the controller serves <path> from <app>
wait_route() {
  local out
  for _ in $(seq 1 40); do
    out=$(ingress_get "$1" || true)
    grep -q "^$2 " <<<"$out" && return 0
    sleep 3
  done
  echo "$1 is not served by $2" >&2; return 1
}
add_path() {  # <path> <pathType> <service>
  kubectl -n "$NS" patch ingress apps --type=json -p="[{\"op\":\"add\",\"path\":\"/spec/rules/0/http/paths/-\",
    \"value\":{\"path\":\"$1\",\"pathType\":\"$2\",\"backend\":{\"service\":{\"name\":\"$3\",\"port\":{\"number\":80}}}}}]"
}

kubectl -n "$NS" create ingress apps --class=nginx --rule="apps.lab.local/app1*=app1:80"
wait_route /app1 app1
