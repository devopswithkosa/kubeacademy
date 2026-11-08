#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

DEP=deploy/$DEPLOY
R="{.spec.template.spec.containers[?(@.name==\"$DEPLOY\")].resources"

REQ_CPU=$(to_millicores "$(jp "$DEP" "$NS" "$R.requests.cpu}")")
REQ_MEM=$(to_mebibytes "$(jp "$DEP" "$NS" "$R.requests.memory}")")
LIM_CPU=$(to_millicores "$(jp "$DEP" "$NS" "$R.limits.cpu}")")
LIM_MEM=$(to_mebibytes "$(jp "$DEP" "$NS" "$R.limits.memory}")")
# Live (non-terminating) $DEPLOY Pods, one "phase|cpu|memory" line each.
POD_REQS=$(jp pods "$NS" "{range .items[*]}{.metadata.deletionTimestamp}|{.status.phase}|{.spec.containers[?(@.name==\"$DEPLOY\")].resources.requests.cpu}|{.spec.containers[?(@.name==\"$DEPLOY\")].resources.requests.memory}{\"\\n\"}{end}" |
  grep '^|' | cut -d'|' -f2-)

check_sh "CPU request was raised above 100m"      '(( REQ_CPU > 100 ))'
check_sh "Memory request was raised above 100Mi"  '(( REQ_MEM > 100 ))'
check_sh "$REPLICAS Running $DEPLOY Pods use the new requests" '
  (( REQ_CPU > 100 && REQ_MEM > 100 )) || exit 1
  n=0
  while IFS="|" read -r ph c m; do
    [[ "$ph" == Running && $(to_millicores "$c") == "$REQ_CPU" && $(to_mebibytes "$m") == "$REQ_MEM" ]] && n=$(( n + 1 ))
  done <<<"$POD_REQS"
  (( n == REPLICAS ))
'
guard_eq "Deployment still has $REPLICAS replicas"     "$REPLICAS"  jp "$DEP" "$NS" '{.spec.replicas}'
pending() { kubectl -n "$NS" get pods --field-selector=status.phase=Pending --no-headers 2>/dev/null | grep -c .; }
guard_eq "No Pods are Pending"                 0  pending
guard_sh "Limits are unchanged (300m / 500Mi)"   '(( LIM_CPU == 300 && LIM_MEM == 500 ))'
guard_sh "Requests are not higher than limits"   '(( REQ_CPU <= LIM_CPU && REQ_MEM <= LIM_MEM ))'

checks_done
