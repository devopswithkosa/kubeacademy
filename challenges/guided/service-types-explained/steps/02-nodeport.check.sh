#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=svc-lab
check_eq "web-nodeport is type NodePort" NodePort jp svc/web-nodeport "$NS" '{.spec.type}'
check_eq "nodePort is 30080"             30080    jp svc/web-nodeport "$NS" '{.spec.ports[0].nodePort}'
check_eq "Selector is app=web"           web      jp svc/web-nodeport "$NS" '{.spec.selector.app}'
check_sh "curl <worker-ip>:30080 returns nginx" '
  ip=$(ka_node_ip "$(ka_worker)")
  for i in 1 2 3 4 5; do
    curl -s -m 5 "http://$ip:30080" | grep -qi nginx && exit 0
    sleep 2
  done
  exit 1
'

checks_done
