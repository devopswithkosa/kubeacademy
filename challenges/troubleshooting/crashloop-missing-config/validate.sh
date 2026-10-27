#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CMD="cat $MOUNT/$CONF_FILE && echo worker started && sleep 3600"

guard_eq "Container command is unchanged"  "$CMD"        jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.containers[0].command[2]}'
guard_eq "Container image is unchanged"    busybox:1.36  jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.containers[0].image}'
guard_eq "Deployment still wants 2 replicas" 2           jp "deploy/$DEPLOY" "$NS" '{.spec.replicas}'
check    "Rollout completes"                             wait_deploy "$NS" "$DEPLOY" 60s
check_eq "2 replicas are available"        2             jp "deploy/$DEPLOY" "$NS" '{.status.availableReplicas}'
check_sh "A worker logs 'worker started'" '
  kubectl -n "$NS" logs "deploy/$DEPLOY" | grep -q "worker started"
'

checks_done
