#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=egress-lab
# dns: name resolves from the client Pod. http <svc>: client gets the page within ~3 s.
dns()  { kubectl -n "$NS" exec deploy/client -- timeout 5 nslookup backend.egress-lab.svc.cluster.local >/dev/null 2>&1; }
http() { kubectl -n "$NS" exec deploy/client -- timeout 6 wget -q -O /dev/null -T 3 "http://$1" >/dev/null 2>&1; }

check_sh "client can reach backend"   'http backend'
check_sh "client cannot reach other"  '! http other'
check_sh "DNS still works"            'dns'
check    "default-deny-egress is still in place" kubectl -n "$NS" get networkpolicy default-deny-egress

checks_done
