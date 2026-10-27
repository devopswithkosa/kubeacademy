#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

C='{.spec.template.spec.containers[0]'
req_mib()   { to_mebibytes "$(jp "deploy/$APP" "$NS" "$C.resources.requests.memory}")"; }
limit_mib() { to_mebibytes "$(jp "deploy/$APP" "$NS" "$C.resources.limits.memory}")"; }
WANT=$(to_mebibytes "$MEM_REQ")

check_eq "Memory request of $APP is $MEM_REQ"  "$WANT"  req_mib
check_sh "All $REPLICAS replicas of $APP are Running and Ready" '
  wait_deploy "$NS" "$APP" 120s &&
  [[ "$(jp "deploy/$APP" "$NS" "{.status.readyReplicas}")" == "$REPLICAS" ]] &&
  [[ -z "$(kubectl -n "$NS" get pods -l app="$APP" --field-selector=status.phase=Pending -o name)" ]]
'
guard_sh "A memory limit is still set and is not lower than the request" '
  l=$(limit_mib); r=$(req_mib); (( l > 0 && l >= r ))
'
guard_eq "Deployment still wants $REPLICAS replicas"  "$REPLICAS"         jp "deploy/$APP" "$NS" '{.spec.replicas}'
guard_eq "Deployment image is unchanged"              nginx:1.27-alpine  jp "deploy/$APP" "$NS" "$C.image}"

checks_done
