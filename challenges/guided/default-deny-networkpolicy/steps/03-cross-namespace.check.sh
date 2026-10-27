#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=netpol-lab
# reach <namespace> <exec-target> <url>: succeeds when the target answers HTTP 200 within 3 s
reach() {
  [[ "$(kubectl -n "$1" exec "$2" -- curl -s -o /dev/null -m 3 -w "%{http_code}" "$3" 2>/dev/null)" == 200 ]]
}
BACKEND=http://backend.netpol-lab.svc.cluster.local

check_sh "prober in netpol-lab-mon can reach backend" 'reach netpol-lab-mon prober "$BACKEND"'
check_sh "fake-prober in netpol-lab still cannot"      '! reach "$NS" fake-prober "$BACKEND"'
check_sh "intruder still cannot"                       '! reach "$NS" intruder "$BACKEND"'
check_sh "frontend still can"                          'reach "$NS" deploy/frontend "$BACKEND"'

checks_done
