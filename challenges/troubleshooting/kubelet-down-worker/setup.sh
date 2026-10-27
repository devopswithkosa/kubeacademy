#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

W=$(ka_worker)
CP=$(ka_controlplane)
[[ -n "$W" && "$W" != "$CP" ]] || { echo "this challenge needs a separate worker node"; exit 1; }
echo "$W" > "$KA_STATE/worker"

# The kubeadm drop-in lives in /etc (older packages) or /usr/lib (pkgs.k8s.io); /etc wins if both exist.
DROPIN=$(on_node "$W" 'for f in /etc/systemd/system/kubelet.service.d/10-kubeadm.conf /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf /lib/systemd/system/kubelet.service.d/10-kubeadm.conf; do if [ -f "$f" ]; then echo "$f"; break; fi; done')
[[ -n "$DROPIN" ]] || { echo "kubelet drop-in 10-kubeadm.conf not found on $W"; exit 1; }
echo "$DROPIN" > "$KA_STATE/dropin"

# Keep pristine copies (first run only, so a re-run never saves a broken file):
# one on the worker, one in KA_STATE on this machine.
[[ -s "$KA_STATE/10-kubeadm.conf" ]] || on_node "$W" "cat '$DROPIN'" > "$KA_STATE/10-kubeadm.conf"
on_node "$W" "mkdir -p /root/.kubeacademy-backup && { [ -f /root/.kubeacademy-backup/10-kubeadm.conf ] || cp '$DROPIN' /root/.kubeacademy-backup/10-kubeadm.conf; }"

# Break it: point the kubelet at a config file that doesn't exist, then stop and disable it.
on_node "$W" "sed -i 's#--config=/var/lib/kubelet/config.yaml#--config=$BAD_CONFIG#' '$DROPIN'
  grep -qF -- '--config=$BAD_CONFIG' '$DROPIN' || echo 'warning: --config flag not found in $DROPIN; only stopping kubelet'
  systemctl daemon-reload
  systemctl disable --now kubelet >/dev/null 2>&1"

# Let the node controller notice (node-monitor-grace-period is ~40-50s).
echo "kubelet stopped on $W; waiting for the node to turn NotReady..."
for _ in $(seq 1 30); do
  st=$(kubectl get node "$W" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null || true)
  [[ "$st" != True ]] && break
  sleep 5
done
