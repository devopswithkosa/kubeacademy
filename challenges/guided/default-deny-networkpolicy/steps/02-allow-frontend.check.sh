#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=netpol-lab
# reach <namespace> <exec-target> <url>: succeeds when the target answers HTTP 200 within 3 s
reach() {
  [[ "$(kubectl -n "$1" exec "$2" -- curl -s -o /dev/null -m 3 -w "%{http_code}" "$3" 2>/dev/null)" == 200 ]]
}
BACKEND=http://backend.netpol-lab.svc.cluster.local

check    "The default-deny policy is still there" kubectl -n "$NS" get networkpolicy default-deny-ingress
check_sh "frontend can reach backend"       'reach "$NS" deploy/frontend "$BACKEND"'
check_sh "intruder still cannot"            '! reach "$NS" intruder "$BACKEND"'
check_sh "fake-prober still cannot"         '! reach "$NS" fake-prober "$BACKEND"'

checks_done
