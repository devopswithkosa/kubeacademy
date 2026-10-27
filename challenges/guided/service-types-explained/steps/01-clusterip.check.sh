#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=svc-lab
check_eq "web-clusterip is type ClusterIP" ClusterIP jp svc/web-clusterip "$NS" '{.spec.type}'
check_match "web-clusterip has a virtual IP" '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' \
  jp svc/web-clusterip "$NS" '{.spec.clusterIP}'
check_eq "Selector is app=web" web jp svc/web-clusterip "$NS" '{.spec.selector.app}'
check_eq "Port is 80"          80  jp svc/web-clusterip "$NS" '{.spec.ports[0].port}'
check_sh "DNS name resolves to the Service VIP" '
  vip=$(jp svc/web-clusterip "$NS" "{.spec.clusterIP}")
  out=$(kubectl -n "$NS" exec client -- nslookup web-clusterip.svc-lab.svc.cluster.local 2>&1 || true)
  [[ -n "$vip" ]] && grep -qwF "$vip" <<<"$out"
'
check_sh "wget through the Service returns nginx" '
  kubectl -n "$NS" exec client -- wget -qO- -T 3 http://web-clusterip | grep -qi nginx
'

checks_done
