#!/usr/bin/env bash
# Cluster helpers available to every challenge's setup.sh, validate.sh and cleanup.sh.
# Challenge scripts load this with:  source "${KA_LIB:?run via ./lab}/k8s.sh"

# Per-challenge scratch dir for backups/markers (set by the engine).
KA_STATE="${KA_STATE:-${KA_HOME:-$HOME/.kubeacademy}/state/manual}"
mkdir -p "$KA_STATE" 2>/dev/null || true

_KA_WORKER=""
_KA_CP=""

# First schedulable worker node (falls back to the first node on single-node clusters).
ka_worker() {
  if [[ -z "$_KA_WORKER" ]]; then
    _KA_WORKER=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' \
      -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    [[ -z "$_KA_WORKER" ]] &&
      _KA_WORKER=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
  fi
  [[ -n "$_KA_WORKER" ]] && echo "$_KA_WORKER"
}

ka_controlplane() {
  if [[ -z "$_KA_CP" ]]; then
    _KA_CP=$(kubectl get nodes -l 'node-role.kubernetes.io/control-plane' \
      -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    [[ -z "$_KA_CP" ]] && _KA_CP=$(hostname -s)
  fi
  echo "$_KA_CP"
}

ka_node_ip() {
  kubectl get node "$1" -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}'
}

# Run a shell command on a node: locally if it is this machine, otherwise over ssh.
on_node() {
  local node="$1"; shift
  local sudo=""
  (( EUID == 0 )) || sudo="sudo"
  if [[ "$node" == "$(hostname -s)" || "$node" == "$(hostname)" ]]; then
    $sudo bash -c "$*"
  else
    ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
      -o ConnectTimeout=10 "$node" "$sudo bash -c $(printf '%q' "$*")"
  fi
}

# Run a command as root on this machine.
as_root() {
  if (( EUID == 0 )); then "$@"; else sudo "$@"; fi
}

ensure_ns() {
  # Cleanups delete namespaces without waiting; if a re-run finds one still terminating,
  # wait for it to go away instead of failing to create objects in it.
  local waited=0
  while [[ "$(kubectl get namespace "$1" -o jsonpath='{.status.phase}' 2>/dev/null)" == Terminating ]]; do
    (( waited >= 180 )) && break
    sleep 3; waited=$(( waited + 3 ))
  done
  kubectl create namespace "$1" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
}

# wait_deploy <namespace> <name> [timeout]
wait_deploy() {
  kubectl -n "$1" rollout status "deployment/$2" --timeout="${3:-120s}" >/dev/null 2>&1
}

api_up() {
  kubectl get --raw=/readyz --request-timeout=5s >/dev/null 2>&1
}

# wait_api [seconds]
wait_api() {
  local limit="${1:-180}" waited=0
  until api_up; do
    (( waited >= limit )) && return 1
    sleep 5; waited=$(( waited + 5 ))
  done
}

default_storageclass() {
  kubectl get storageclass \
    -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{"\n"}{end}' |
    head -1
}

# node_ready <node> [seconds]
node_ready() {
  kubectl wait --for=condition=Ready "node/$1" --timeout="${2:-120}s" >/dev/null 2>&1
}

# Install metrics-server only when the cluster doesn't already have one.
ensure_metrics_server() {
  if kubectl -n kube-system get deploy metrics-server >/dev/null 2>&1; then
    return 0
  fi
  touch "$KA_STATE/installed-metrics-server"
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml >/dev/null
  kubectl -n kube-system patch deployment metrics-server --type=json \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
  kubectl -n kube-system rollout status deployment metrics-server --timeout=180s >/dev/null
}

# Remove metrics-server only if this challenge installed it.
release_metrics_server() {
  if [[ -f "$KA_STATE/installed-metrics-server" ]]; then
    kubectl delete -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml \
      --ignore-not-found >/dev/null 2>&1 || true
    rm -f "$KA_STATE/installed-metrics-server"
  fi
}
