#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
REPLICAS=3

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

# 1. Scale to 0, then see what the node can give and what other Pods already request.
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

# 2. Equal share of what's free, ~10% headroom, at most 30% of allocatable, rounded down to 10.
cpu=$(( (alloc_cpu - used_cpu) / REPLICAS * 9 / 10 ))
mem=$(( (alloc_mem - used_mem) / REPLICAS * 9 / 10 ))
(( cpu > alloc_cpu * 30 / 100 )) && cpu=$(( alloc_cpu * 30 / 100 ))
(( mem > alloc_mem * 30 / 100 )) && mem=$(( alloc_mem * 30 / 100 ))
cpu=$(( cpu / 10 * 10 )); mem=$(( mem / 10 * 10 ))
echo "node $WORKER: allocatable ${alloc_cpu}m/${alloc_mem}Mi, other Pods ${used_cpu}m/${used_mem}Mi -> ${cpu}m/${mem}Mi per Pod"
(( cpu * 100 >= alloc_cpu * 10 && mem * 100 >= alloc_mem * 10 )) ||
  { echo "less than 10% of $WORKER is free per Pod"; exit 1; }

# 3. Same requests and limits on the init container and the main container.
R="{\"requests\":{\"cpu\":\"${cpu}m\",\"memory\":\"${mem}Mi\"},\"limits\":{\"cpu\":\"${cpu}m\",\"memory\":\"${mem}Mi\"}}"
kubectl -n "$NS" patch deploy "$DEPLOY" -p "{\"spec\":{\"template\":{\"spec\":{
  \"initContainers\":[{\"name\":\"fetch-assets\",\"resources\":$R}],
  \"containers\":[{\"name\":\"web\",\"resources\":$R}]}}}}"

kubectl -n "$NS" scale deploy "$DEPLOY" --replicas=3
kubectl -n "$NS" rollout status deploy "$DEPLOY" --timeout=240s
kubectl -n "$NS" get pods -o wide
