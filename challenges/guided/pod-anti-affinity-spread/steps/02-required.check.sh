#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=affinity-lab
A='{.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[0]'
cache_pods() {
  kubectl -n "$NS" get pods -l app=cache --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,P:.status.phase,N:.spec.nodeName | awk '$1=="<none>"'
}
check_eq "cache has required anti-affinity on kubernetes.io/hostname" kubernetes.io/hostname \
  jp deploy/cache "$NS" "$A.topologyKey}"
check_eq "cache wants 3 replicas" 3 jp deploy/cache "$NS" '{.spec.replicas}'
check_sh "Running cache Pods are all on different nodes" '
  nodes=$(cache_pods | awk "\$2==\"Running\" {print \$3}")
  [[ -n "$nodes" ]] && [[ $(sort <<<"$nodes" | uniq -d | wc -l) -eq 0 ]]
'
check_sh "At least one cache Pod is Pending" '
  cache_pods | awk "\$2==\"Pending\" {ok=1} END {exit !ok}"
'

checks_done
