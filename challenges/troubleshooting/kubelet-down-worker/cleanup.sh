#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

bash "$CHALLENGE_DIR/restore.sh" || true
W=$(cat "$KA_STATE/worker" 2>/dev/null || ka_worker)
[[ -n "$W" ]] && on_node "$W" 'rm -f /root/.kubeacademy-backup/10-kubeadm.conf; rmdir /root/.kubeacademy-backup 2>/dev/null; true' 2>/dev/null
rm -f "$KA_STATE/10-kubeadm.conf" "$KA_STATE/dropin" "$KA_STATE/worker"
true
