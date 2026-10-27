#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=init-lab
# Current (non-terminating) app Pods that have the init container (same fields as the check):
# 1 deletion | 2 init name | 3 init running since | 4 init terminated reason | 5 init restarts | 6 app restarts | 7 app ready
init_pods() {
  kubectl -n "$NS" get pods -l app=app -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}{"|"}{.spec.initContainers[0].name}{"|"}{.status.initContainerStatuses[0].state.running.startedAt}{"|"}{.status.initContainerStatuses[0].state.terminated.reason}{"|"}{.status.initContainerStatuses[0].restartCount}{"|"}{.status.containerStatuses[0].restartCount}{"|"}{.status.containerStatuses[0].ready}{"\n"}{end}' |
    awk -F'|' '$1=="" && $2!=""'
}
# wait_pods <awk condition> <tries> [interval]: poll init_pods until a Pod matches
wait_pods() {
  local out
  for _ in $(seq 1 "$2"); do
    out=$(init_pods || true)
    awk -F"|" "$1 {ok=1} END {exit !ok}" <<<"$out" && return 0
    sleep "${3:-3}"
  done
  echo "timed out waiting for: $1" >&2; return 1
}

kubectl -n "$NS" patch deployment app -p '{"spec":{"template":{"spec":{"initContainers":[{"name":"wait-for-db","image":"busybox:1.36","command":["sh","-c","until wget -q -T 2 -O /dev/null http://db; do echo waiting for db; sleep 2; done"]}]}}}}'
# The new Pod should sit in Init:0/1 (init container running).
wait_pods '$3!=""' 40
