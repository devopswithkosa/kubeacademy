#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=init-lab
# Current (non-terminating) app Pods that have the init container.
init_pods() {
  kubectl -n "$NS" get pods -l app=app -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}{"|"}{.spec.initContainers[0].name}{"|"}{.status.initContainerStatuses[0].state.running.startedAt}{"|"}{.status.initContainerStatuses[0].state.terminated.reason}{"|"}{.status.initContainerStatuses[0].restartCount}{"|"}{.status.containerStatuses[0].restartCount}{"|"}{.status.containerStatuses[0].ready}{"\n"}{end}' |
    awk -F'|' '$1=="" && $2!=""'
}
# Fields: 1 deletion | 2 init name | 3 init running since | 4 init terminated reason | 5 init restarts | 6 app restarts | 7 app ready
check_eq "db is back to 1 replica"     1 jp deploy/db "$NS" '{.spec.replicas}'
check    "db rollout finished"           wait_deploy "$NS" db 90s
check_sh "The app container is Ready again" '
  init_pods | awk -F"|" "\$7==\"true\" {ok=1} END {exit !ok}"
'

checks_done
