#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=svc-lab
check_eq "web-headless has clusterIP: None" None jp svc/web-headless "$NS" '{.spec.clusterIP}'
check_eq "Selector is app=web"              web  jp svc/web-headless "$NS" '{.spec.selector.app}'
check_sh "DNS returns the Pod IPs (all 3)" '
  out=$(kubectl -n "$NS" exec client -- nslookup web-headless.svc-lab.svc.cluster.local 2>&1 || true)
  ips=$(kubectl -n "$NS" get pods -l app=web -o jsonpath="{.items[*].status.podIP}")
  n=0
  for ip in $ips; do grep -qwF "$ip" <<<"$out" && n=$((n + 1)); done
  (( n == 3 ))
'

checks_done
