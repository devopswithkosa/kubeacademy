#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)

m_cpu() {  # CPU quantity -> millicores
  local q="$1"
  case "$q" in
    "") echo 0 ;;
    *m) echo "${q%m}" ;;
    *) awk -v v="$q" 'BEGIN { printf "%d", v * 1000 }' ;;
  esac
}
m_mem() {  # memory quantity -> MiB
  local q="$1"
  case "$q" in
    "") echo 0 ;;
    *Ki) echo $(( ${q%Ki} / 1024 )) ;;
    *Mi) echo "${q%Mi}" ;;
    *Gi) echo $(( ${q%Gi} * 1024 )) ;;
    *k) echo $(( ${q%k} * 1000 / 1048576 )) ;;
    *M) echo $(( ${q%M} * 1000000 / 1048576 )) ;;
    *G) echo $(( ${q%G} * 1000000000 / 1048576 )) ;;
    *) echo $(( q / 1048576 )) ;;
  esac
}

# 1. Stop our Pods so they don't count, then see what everything else requests on the node.
kubectl -n "$NS" scale deploy "$DEPLOY" --replicas=0
kubectl -n "$NS" wait --for=delete pod -l "app=$DEPLOY" --timeout=120s >/dev/null 2>&1 || true

alloc_cpu=$(m_cpu "$(kubectl get node "$WORKER" -o jsonpath='{.status.allocatable.cpu}')")
alloc_mem=$(m_mem "$(kubectl get node "$WORKER" -o jsonpath='{.status.allocatable.memory}')")
used_cpu=0 used_mem=0
while IFS='|' read -r ns phase reqs; do
  [[ -z "$ns" || "$ns" == "$NS" || "$phase" == Succeeded || "$phase" == Failed ]] && continue
  IFS=';' read -ra parts <<<"$reqs"
  for p in "${parts[@]}"; do
    [[ -n "$p" ]] || continue
    used_cpu=$(( used_cpu + $(m_cpu "${p%%,*}") ))
    used_mem=$(( used_mem + $(m_mem "${p#*,}") ))
  done
done < <(kubectl get pods -A --field-selector "spec.nodeName=$WORKER" \
  -o jsonpath='{range .items[*]}{.metadata.namespace}|{.status.phase}|{range .spec.containers[*]}{.resources.requests.cpu},{.resources.requests.memory};{end}{"\n"}{end}')

# 2. Equal share per replica with ~10% headroom, rounded down to 10, capped at the limits.
cpu=$(( (alloc_cpu - used_cpu) / REPLICAS * 9 / 10 / 10 * 10 ))
mem=$(( (alloc_mem - used_mem) / REPLICAS * 9 / 10 / 10 * 10 ))
(( cpu > 300 )) && cpu=300
(( mem > 500 )) && mem=500
echo "node $WORKER: allocatable ${alloc_cpu}m/${alloc_mem}Mi, other Pods ${used_cpu}m/${used_mem}Mi -> ${cpu}m/${mem}Mi per replica"
(( cpu > 100 && mem > 100 )) || { echo "not enough free capacity on $WORKER"; exit 1; }

kubectl -n "$NS" set resources deploy "$DEPLOY" -c "$DEPLOY" --requests="cpu=${cpu}m,memory=${mem}Mi"
kubectl -n "$NS" scale deploy "$DEPLOY" --replicas="$REPLICAS"
kubectl -n "$NS" rollout status deploy "$DEPLOY" --timeout=180s
kubectl -n "$NS" get pods -o wide
