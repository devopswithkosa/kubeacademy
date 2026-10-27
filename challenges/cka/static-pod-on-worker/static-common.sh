#!/usr/bin/env bash
# Shared helpers: source "$CHALLENGE_DIR/static-common.sh" (after ${KA_LIB}/k8s.sh or checks.sh).
declare -F on_node >/dev/null || source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)

# The worker kubelet's static Pod directory.
static_dir() {
  local d
  d=$(on_node "$WORKER" "awk '/^staticPodPath:/ { print \$2 }' /var/lib/kubelet/config.yaml" 2>/dev/null |
    tr -d "\"'" | head -1)
  echo "${d:-/etc/kubernetes/manifests}"
}

# Files in that directory that declare a Pod named $POD.
static_files() {
  local dir pat
  dir=$(static_dir)
  pat="^[[:space:]]*name:[[:space:]]*[\"']?${POD}[\"']?[[:space:]]*\$"
  on_node "$WORKER" "grep -lE $(printf %q "$pat") $(printf %q "$dir")/* 2>/dev/null" 2>/dev/null
}
