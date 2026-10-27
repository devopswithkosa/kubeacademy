#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=egress-lab
# dns: name resolves from the client Pod. http <svc>: client gets the page within ~3 s.
dns()  { kubectl -n "$NS" exec deploy/client -- timeout 5 nslookup backend.egress-lab.svc.cluster.local >/dev/null 2>&1; }
http() { kubectl -n "$NS" exec deploy/client -- timeout 6 wget -q -O /dev/null -T 3 "http://$1" >/dev/null 2>&1; }

check_sh "A policy selects all Pods and denies all egress" '
  kubectl -n "$NS" get networkpolicy \
    -o jsonpath="{range .items[*]}{.metadata.name}{\"|\"}{.spec.podSelector.matchLabels}{.spec.podSelector.matchExpressions}{\"|\"}{.spec.policyTypes[*]}{\"|\"}{.spec.egress}{\"\n\"}{end}" \
    | grep -Eq "^[^|]+\|\|[^|]*Egress[^|]*\|(\[\])?$"
'
check_sh "DNS lookups from client now fail" '! dns'
check_sh "client can no longer reach backend" '! http backend'

checks_done
