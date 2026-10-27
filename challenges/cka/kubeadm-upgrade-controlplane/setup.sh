#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

[[ -f /etc/kubernetes/manifests/kube-apiserver.yaml ]] ||
  as_root test -f /etc/kubernetes/manifests/kube-apiserver.yaml ||
  { echo "run this on the control plane node"; exit 1; }

if ! curl -fsSI "https://pkgs.k8s.io/core:/stable:/v$TO_MINOR/deb/Release" >/dev/null 2>&1; then
  echo "Kubernetes v$TO_MINOR packages are not available on pkgs.k8s.io (yet) — nothing to upgrade to."
  exit 1
fi
if ! grep -rqs 'pkgs.k8s.io' /etc/apt/sources.list.d/; then
  echo "no pkgs.k8s.io apt repository configured on this node"
  exit 1
fi

# Remember the starting point (informational; the upgrade can't be undone).
kubectl get node "$(ka_controlplane)" -o jsonpath='{.status.nodeInfo.kubeletVersion}' \
  > "$KA_STATE/kubelet-version-before" 2>/dev/null || true
echo "control plane runs $FROM_VERSION; target is the latest v$TO_MINOR.x — this takes ~10 minutes"
