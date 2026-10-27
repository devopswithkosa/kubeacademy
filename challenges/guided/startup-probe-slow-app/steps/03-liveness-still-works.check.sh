#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=startup-lab
# Only look at current Pods that have the startupProbe (the fixed revision).
fixed_pods() {
  kubectl -n "$NS" get pods -l app=slow --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,S:.spec.containers[0].startupProbe.periodSeconds,R:.status.containerStatuses[0].restartCount,READY:.status.containerStatuses[0].ready \
    | awk '$1=="<none>" && $2!="<none>"'
}
check_sh "liveness restarted the fixed Pod at least once" '
  fixed_pods | awk "\$3>=1 {ok=1} END {exit !ok}"
'
check_sh "The Pod recovered and is Ready again" '
  fixed_pods | awk "\$3>=1 && \$4==\"true\" {ok=1} END {exit !ok}"
'

checks_done
