#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=netpol-lab
# reach <namespace> <exec-target> <url>: succeeds when the target answers HTTP 200 within 3 s
reach() {
  [[ "$(kubectl -n "$1" exec "$2" -- curl -s -o /dev/null -m 3 -w "%{http_code}" "$3" 2>/dev/null)" == 200 ]]
}
BACKEND=http://backend.netpol-lab.svc.cluster.local

check_sh "A policy selects all Pods and denies all ingress" '
  kubectl -n "$NS" get networkpolicy \
    -o jsonpath="{range .items[*]}{.metadata.name}{\"|\"}{.spec.podSelector.matchLabels}{.spec.podSelector.matchExpressions}{\"|\"}{.spec.policyTypes[*]}{\"|\"}{.spec.ingress}{\"\n\"}{end}" \
    | grep -Eq "^[^|]+\|\|[^|]*Ingress[^|]*\|(\[\])?$"
'
check_sh "frontend can no longer reach backend" '! reach "$NS" deploy/frontend "$BACKEND"'
check_sh "intruder can no longer reach backend" '! reach "$NS" intruder "$BACKEND"'

checks_done
