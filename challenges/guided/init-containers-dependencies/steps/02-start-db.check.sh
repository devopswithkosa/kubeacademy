#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=init-lab
# Current (non-terminating) app Pods that have the init container.
init_pods() {
  kubectl -n "$NS" get pods -l app=app -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}{"|"}{.spec.initContainers[0].name}{"|"}{.status.initContainerStatuses[0].state.running.startedAt}{"|"}{.status.initContainerStatuses[0].state.terminated.reason}{"|"}{.status.initContainerStatuses[0].restartCount}{"|"}{.status.containerStatuses[0].restartCount}{"|"}{.status.containerStatuses[0].ready}{"\n"}{end}' |
    awk -F'|' '$1=="" && $2!=""'
}
# Fields: 1 deletion | 2 init name | 3 init running since | 4 init terminated reason | 5 init restarts | 6 app restarts | 7 app ready
check    "Service db exists"                 kubectl -n "$NS" get svc db
check_sh "Service db has endpoints" '
  [[ -n "$(kubectl -n "$NS" get endpointslices -l kubernetes.io/service-name=db -o jsonpath="{.items[*].endpoints[*].addresses[0]}")" ]]
'
check    "app rollout finished"              wait_deploy "$NS" app 120s
check_sh "The init container completed" '
  init_pods | awk -F"|" "\$4==\"Completed\" {ok=1} END {exit !ok}"
'
check_sh "The app container is Ready" '
  init_pods | awk -F"|" "\$4==\"Completed\" && \$7==\"true\" {ok=1} END {exit !ok}"
'

checks_done
