#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CMD="$BATCH_CMD"
C='{.spec.template.spec.containers[0]'

# "name restartCount lastTerminationReason" for $DEPLOY Pods that are not being deleted.
current_pods() {
  kubectl -n "$NS" get pods -l "app=$DEPLOY" --no-headers \
    -o custom-columns='N:.metadata.name,D:.metadata.deletionTimestamp,R:.status.containerStatuses[0].restartCount,L:.status.containerStatuses[0].lastState.terminated.reason' |
    awk '$2 == "<none>" { print $1, $3, $4 }' | sort
}

guard_eq "Container command is unchanged"  "$CMD"        jp "deploy/$DEPLOY" "$NS" "$C.command[2]}"
guard_eq "Container image is unchanged"    busybox:1.36  jp "deploy/$DEPLOY" "$NS" "$C.image}"
limit_ok() {
  local lim
  lim=$(jp "deploy/$DEPLOY" "$NS" "$C.resources.limits.memory}")
  [[ -n "$lim" ]] && (( $(to_mebibytes "$lim") >= MIN_LIMIT_MI ))
}

# Between OOMKills the broken Pod is briefly Running (no readiness probe), so the outcome
# checks only count once the limit has actually been raised.
check    "Memory limit is at least $MIN_LIMIT"                limit_ok
check_sh "Rollout with the new limit completes"          'limit_ok && wait_deploy "$NS" "$DEPLOY" 90s'
check_sh "1 replica is available with the new limit" \
  'limit_ok && [[ "$(jp "deploy/$DEPLOY" "$NS" "{.status.availableReplicas}")" == 1 ]]'
check_sh "No OOMKill or restart during a 25s observation (2+ batches)" '
  limit_ok || exit 1
  before=$(current_pods)
  [[ -n "$before" ]] || exit 1
  sleep 25
  after=$(current_pods)
  [[ "$before" == "$after" ]] && ! grep -q OOMKilled <<<"$after" &&
    ! awk "{ if (\$2 != 0) bad=1 } END { exit !bad }" <<<"$after"
'
check_sh "Logs show a completed batch" '
  limit_ok && kubectl -n "$NS" logs "deploy/$DEPLOY" --tail=20 | grep -q "batch done"
'

checks_done
