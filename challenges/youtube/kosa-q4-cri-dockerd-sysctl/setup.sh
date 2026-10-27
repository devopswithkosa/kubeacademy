#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

URL=https://github.com/Mirantis/cri-dockerd/releases/download/v0.3.20/cri-dockerd_0.3.20.3-0.debian-bullseye_amd64.deb
KEYS="net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding net.ipv4.ip_forward net.netfilter.nf_conntrack_max"

# Snapshot the node only the first time, so a re-run doesn't record the candidate's changes.
if [[ ! -f "$KA_STATE/sysctl.orig" ]]; then
  for key in $KEYS; do
    echo "$key=$(sysctl -n "$key" 2>/dev/null || true)"
  done > "$KA_STATE/sysctl.orig"
  ls -1 /etc/sysctl.d/ 2>/dev/null > "$KA_STATE/sysctl.d.list" || true
  mkdir -p "$KA_STATE/sysctl.d.orig"
  cp -a /etc/sysctl.d/. "$KA_STATE/sysctl.d.orig/" 2>/dev/null || true
  if [[ -f /etc/sysctl.conf ]]; then cp /etc/sysctl.conf "$KA_STATE/sysctl.conf.orig"; fi
  if dpkg -s cri-dockerd >/dev/null 2>&1; then touch "$KA_STATE/preinstalled"; fi
fi

# kube-proxy usually raises nf_conntrack_max to 131072 by itself; lower it so the task
# actually needs doing (65536 is still plenty for a lab node).
if [[ "$(sysctl -n net.netfilter.nf_conntrack_max 2>/dev/null || echo 0)" == 131072 ]]; then
  as_root sysctl -qw net.netfilter.nf_conntrack_max=65536 || true
fi

echo "Downloading cri-dockerd 0.3.20 to ~/cri-dockerd.deb ..."
curl -fsSL --retry 3 -o "$HOME/cri-dockerd.deb" "$URL"
echo "Ready: $HOME/cri-dockerd.deb"
