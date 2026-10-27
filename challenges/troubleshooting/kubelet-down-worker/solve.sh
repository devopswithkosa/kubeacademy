#!/usr/bin/env bash
# Reference solution: fix the --config path in the kubeadm drop-in, reload, enable and start kubelet.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

W=$(cat "$KA_STATE/worker" 2>/dev/null || ka_worker)

# Like `systemctl cat kubelet`: find the drop-in that carries the wrong path, and fix it.
on_node "$W" "
  for f in /etc/systemd/system/kubelet.service.d/*.conf /usr/lib/systemd/system/kubelet.service.d/*.conf /lib/systemd/system/kubelet.service.d/*.conf; do
    [ -f \"\$f\" ] && grep -qF -- '--config=$BAD_CONFIG' \"\$f\" && sed -i 's#--config=$BAD_CONFIG#--config=/var/lib/kubelet/config.yaml#' \"\$f\"
  done
  systemctl daemon-reload
  systemctl enable kubelet >/dev/null 2>&1
  systemctl restart kubelet"

node_ready "$W" 180 || { echo "node $W did not become Ready" >&2; exit 1; }

# Make sure the kubelet stays up (the validator watches NRestarts for 15s).
for _ in $(seq 1 12); do
  r1=$(on_node "$W" 'systemctl show kubelet -p NRestarts --value')
  sleep 10
  r2=$(on_node "$W" 'systemctl show kubelet -p NRestarts --value')
  if [[ -n "$r1" && "$r1" == "$r2" ]] && on_node "$W" 'systemctl is-active --quiet kubelet'; then
    exit 0
  fi
done
echo "kubelet on $W keeps restarting" >&2
exit 1
