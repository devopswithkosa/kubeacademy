#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"
source "$CHALLENGE_DIR/static-common.sh"

MIRROR="pod/$POD-$WORKER"

check_sh "A manifest for '$POD' is in $WORKER's static Pod directory" '[[ -n "$(static_files)" ]]'
check_sh "Mirror Pod $POD-$WORKER exists in '$NS' (created by the kubelet)" '
  [[ -n "$(jp "$MIRROR" "$NS" "{.metadata.annotations.kubernetes\.io/config\.mirror}")" ]]
'
check_eq "It runs on $WORKER"                 "$WORKER"  jp "$MIRROR" "$NS" '{.spec.nodeName}'
check_eq "It uses image $IMAGE"               "$IMAGE"   jp "$MIRROR" "$NS" '{.spec.containers[0].image}'
check_sh "It is Running and Ready" '
  for i in $(seq 1 12); do
    [[ "$(jp "$MIRROR" "$NS" "{.status.phase}")" == Running &&
       "$(jp "$MIRROR" "$NS" "{.status.conditions[?(@.type==\"Ready\")].status}")" == True ]] && exit 0
    sleep 5
  done
  exit 1
'

checks_done
