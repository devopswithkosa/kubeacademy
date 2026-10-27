#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=affinity-lab
cache_pods() {
  kubectl -n "$NS" get pods -l app=cache --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,P:.status.phase,N:.spec.nodeName | awk '$1=="<none>"'
}
check_eq "cache has 2 replicas"  2 jp deploy/cache "$NS" '{.spec.replicas}'
check    "cache rollout finished"  wait_deploy "$NS" cache 60s
check_sh "No cache Pod is Pending" '! cache_pods | grep -q Pending'
check_sh "The 2 cache Pods are on different nodes" '
  [[ $(cache_pods | awk "\$2==\"Running\" {print \$3}" | sort -u | wc -l) -eq 2 ]]
'

checks_done
