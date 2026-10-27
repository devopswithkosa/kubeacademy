#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

D=deploy/$DEPLOY
WORKER=$(ka_worker)
INIT='{.spec.template.spec.initContainers[?(@.name=="fetch-assets")].resources'
MAIN='{.spec.template.spec.containers[?(@.name=="web")].resources'

ALLOC_CPU=$(to_millicores "$(jp "node/$WORKER" "" '{.status.allocatable.cpu}')")
ALLOC_MEM=$(to_mebibytes "$(jp "node/$WORKER" "" '{.status.allocatable.memory}')")
cpu() { to_millicores "$(jp "$D" "$NS" "$1.$2.cpu}")"; }
mem() { to_mebibytes "$(jp "$D" "$NS" "$1.$2.memory}")"; }
# pct_ok <value> <allocatable>: 10% <= value <= 33% of allocatable
pct_ok() { (( $2 > 0 && $1 * 100 >= $2 * 10 && $1 * 100 <= $2 * 33 )); }

guard_eq "Deployment is scaled back to 3 replicas"  3  jp "$D" "$NS" '{.spec.replicas}'
check_sh "All 3 Pods are Running and Ready with the new resources" '
  (( $(cpu "$MAIN" requests) > 0 && $(mem "$MAIN" requests) > 0 )) &&
  wait_deploy "$NS" "$DEPLOY" 120s &&
  [[ "$(jp "$D" "$NS" "{.status.updatedReplicas}")" == 3 ]] &&
  [[ "$(jp "$D" "$NS" "{.status.readyReplicas}")" == 3 ]]
'
check_sh "CPU and memory requests set on fetch-assets and web" '
  (( $(cpu "$INIT" requests) > 0 && $(mem "$INIT" requests) > 0 &&
     $(cpu "$MAIN" requests) > 0 && $(mem "$MAIN" requests) > 0 ))
'
check_sh "CPU and memory limits set on fetch-assets and web" '
  (( $(cpu "$INIT" limits) > 0 && $(mem "$INIT" limits) > 0 &&
     $(cpu "$MAIN" limits) > 0 && $(mem "$MAIN" limits) > 0 ))
'
check_sh "fetch-assets requests == web requests" '
  (( $(cpu "$MAIN" requests) > 0 && $(mem "$MAIN" requests) > 0 )) &&
    [[ $(cpu "$INIT" requests) == $(cpu "$MAIN" requests) && $(mem "$INIT" requests) == $(mem "$MAIN" requests) ]]
'
check_sh "fetch-assets limits == web limits" '
  (( $(cpu "$MAIN" limits) > 0 && $(mem "$MAIN" limits) > 0 )) &&
    [[ $(cpu "$INIT" limits) == $(cpu "$MAIN" limits) && $(mem "$INIT" limits) == $(mem "$MAIN" limits) ]]
'
check_sh "Per-Pod CPU request is 10-33% of the node's allocatable CPU" '
  pct_ok "$(cpu "$MAIN" requests)" "$ALLOC_CPU"
'
check_sh "Per-Pod memory request is 10-33% of the node's allocatable memory" '
  pct_ok "$(mem "$MAIN" requests)" "$ALLOC_MEM"
'
check_sh "All running Pods have identical requests" '
  out=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" --field-selector=status.phase=Running \
    -o jsonpath="{range .items[*]}{.spec.containers[0].resources.requests.cpu}/{.spec.containers[0].resources.requests.memory}{\"\\n\"}{end}")
  (( $(grep -c . <<<"$out") >= 3 )) &&
    ! grep -Evq "^[^/]+/[^/]+$" <<<"$out" &&
    (( $(sort -u <<<"$out" | wc -l) == 1 ))
'

checks_done
