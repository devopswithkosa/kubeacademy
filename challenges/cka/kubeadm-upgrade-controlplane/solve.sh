#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

export DEBIAN_FRONTEND=noninteractive
CP=$(ka_controlplane)

# 1. Repository -> v$TO_MINOR, then kubeadm.
for f in $(grep -rls 'pkgs.k8s.io' /etc/apt/sources.list.d/); do
  as_root sed -i -E "s#/v[0-9]+\.[0-9]+/deb#/v${TO_MINOR}/deb#g" "$f"
done
as_root apt-get update -q >/dev/null
VER=$(apt-cache madison kubeadm | awk '{ print $3 }' | grep "^${TO_MINOR}\." | sort -V | tail -1)
[[ -n "$VER" ]] || { echo "no kubeadm $TO_MINOR.x package found"; exit 1; }
echo "upgrading to $VER"

as_root apt-mark unhold kubeadm kubelet kubectl >/dev/null
as_root apt-get install -y -q kubeadm="$VER" >/dev/null

# 2. Control plane.
as_root kubeadm upgrade apply -y "v${VER%%-*}"

# 3. Drain, kubelet + kubectl, restart, uncordon.
kubectl drain "$CP" --ignore-daemonsets --delete-emptydir-data --force --timeout=300s
as_root apt-get install -y -q kubelet="$VER" kubectl="$VER" >/dev/null
as_root apt-mark hold kubeadm kubelet kubectl >/dev/null
as_root systemctl daemon-reload
as_root systemctl restart kubelet

wait_api 240
for _ in $(seq 1 36); do
  [[ "$(kubectl get node "$CP" -o jsonpath='{.status.nodeInfo.kubeletVersion}')" == "v${VER%%-*}" ]] && break
  sleep 5
done
node_ready "$CP" 180
kubectl uncordon "$CP"
