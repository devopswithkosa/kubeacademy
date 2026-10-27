#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=egress-lab
# dns: name resolves from the client Pod. http <svc>: client gets the page within ~3 s.
dns()  { kubectl -n "$NS" exec deploy/client -- timeout 5 nslookup backend.egress-lab.svc.cluster.local >/dev/null 2>&1; }
http() { kubectl -n "$NS" exec deploy/client -- timeout 6 wget -q -O /dev/null -T 3 "http://$1" >/dev/null 2>&1; }

check_sh "Some policy allows TCP 53 egress (not just UDP)" '
  kubectl -n "$NS" get networkpolicy -o jsonpath="{.items[*].spec.egress[*].ports[?(@.protocol==\"TCP\")].port}" | grep -qw 53
'
check_sh "DNS lookups from client work again" 'dns'
check_sh "client still cannot reach backend"  '! http backend'
check_sh "client still cannot reach other"    '! http other'

checks_done
