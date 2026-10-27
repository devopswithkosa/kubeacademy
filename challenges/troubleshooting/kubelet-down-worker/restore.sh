#!/usr/bin/env bash
# Puts the original kubelet drop-in back and starts kubelet if the worker is still broken.
source "${KA_LIB:?run via ./lab}/k8s.sh"

[[ -f "$KA_STATE/dropin" ]] || exit 0          # setup never ran
BAD="${BAD_CONFIG:-/var/lib/kubelet/config.yml}"
W=$(cat "$KA_STATE/worker" 2>/dev/null || ka_worker)
DROPIN=$(cat "$KA_STATE/dropin")

node_ready() {
  [[ "$(kubectl get node "$W" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" == True ]]
}

healthy=true
on_node "$W" "systemctl is-active --quiet kubelet && systemctl is-enabled --quiet kubelet && ! grep -qF -- '--config=$BAD' '$DROPIN'" || healthy=false
node_ready || healthy=false

if [[ "$healthy" == false ]]; then
  if on_node "$W" "test -s /root/.kubeacademy-backup/10-kubeadm.conf"; then
    on_node "$W" "cp /root/.kubeacademy-backup/10-kubeadm.conf '$DROPIN'"
  elif [[ -s "$KA_STATE/10-kubeadm.conf" ]]; then
    on_node "$W" "cat > '$DROPIN'" < "$KA_STATE/10-kubeadm.conf"
  fi
  on_node "$W" "systemctl daemon-reload && systemctl enable kubelet >/dev/null 2>&1 && systemctl restart kubelet"
  echo "restored kubelet on $W"
  for _ in $(seq 1 24); do node_ready && break; sleep 5; done
fi
wait_api 120
