#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=topology-lab
# Live (non-terminating) web Pods: "<phase> <node>"
web_pods() {
  kubectl -n "$NS" get pods -l app=web --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,P:.status.phase,N:.spec.nodeName | awk '$1=="<none>" {print $2, $3}'
}
# Max minus min Running web Pods per node, counting every node (also empty ones).
skew() {
  local running n c max=-1 min=999999
  running=$(web_pods | awk '$1=="Running" {print $2}')
  for n in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do
    c=$(grep -cx "$n" <<<"$running")
    (( c > max )) && max=$c
    (( c < min )) && min=$c
  done
  echo $(( max - min ))
}
check_eq "The worker node is cordoned" true jp "node/$(ka_worker)" "" '{.spec.unschedulable}'
check_eq "web wants 6 replicas"        6    jp deploy/web "$NS" '{.spec.replicas}'
check_sh "At least one web Pod is Pending" 'web_pods | awk "\$1==\"Pending\" {ok=1} END {exit !ok}"'
check_sh "Running Pods still respect maxSkew 1" '(( $(skew) <= 1 ))'

checks_done
