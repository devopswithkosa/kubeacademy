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
T='{.spec.template.spec.topologySpreadConstraints[0]'
check_eq    "maxSkew is 1"                    1                      jp deploy/web "$NS" "$T.maxSkew}"
check_eq    "topologyKey is kubernetes.io/hostname" kubernetes.io/hostname jp deploy/web "$NS" "$T.topologyKey}"
check_eq    "whenUnsatisfiable is DoNotSchedule" DoNotSchedule       jp deploy/web "$NS" "$T.whenUnsatisfiable}"
check_match "matchLabelKeys has pod-template-hash" pod-template-hash jp deploy/web "$NS" "$T.matchLabelKeys}"
check_eq    "4 replicas"                      4                      jp deploy/web "$NS" '{.spec.replicas}'
check       "Rollout finished"                                       wait_deploy "$NS" web 90s
check_sh    "Pods are balanced across nodes (skew <= 1)" '(( $(skew) <= 1 ))'

checks_done
