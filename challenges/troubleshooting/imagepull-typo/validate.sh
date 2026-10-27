#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

check_eq "Deployment uses image $IMAGE"  "$IMAGE"  jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.containers[0].image}'
guard_eq "Deployment still wants 2 replicas"  2    jp "deploy/$DEPLOY" "$NS" '{.spec.replicas}'
check    "Rollout completes"                       wait_deploy "$NS" "$DEPLOY" 90s
check_eq "2 replicas are available"           2    jp "deploy/$DEPLOY" "$NS" '{.status.availableReplicas}'
check_sh "All $DEPLOY Pods run $IMAGE and none is stuck pulling" '
  imgs=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" -o jsonpath="{range .items[*]}{.spec.containers[0].image}{\"\n\"}{end}")
  [[ -n "$imgs" && -z "$(grep -vxF "$IMAGE" <<<"$imgs")" ]] &&
  ! kubectl -n "$NS" get pods -l "app=$DEPLOY" --no-headers | grep -Eq "ErrImagePull|ImagePullBackOff|InvalidImageName"
'

checks_done
