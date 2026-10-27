#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=debug-lab
W=$(ka_worker)
# Non-interactive variant of: kubectl debug node/$W -it --image=busybox:1.36  (then chroot /host; crictl ps)
kubectl -n "$NS" debug "node/$W" --image=busybox:1.36 -- chroot /host crictl ps
for _ in $(seq 1 30); do
  kubectl get pods -A --no-headers -o custom-columns=N:.metadata.name | grep -q "^node-debugger-$W-" && exit 0
  sleep 2
done
echo "node debugger Pod not found" >&2; exit 1
