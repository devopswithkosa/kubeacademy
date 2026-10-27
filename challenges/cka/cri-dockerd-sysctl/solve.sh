#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

as_root dpkg -i "$HOME/cri-dockerd.deb" || as_root apt-get -f install -y
as_root systemctl daemon-reload
as_root systemctl enable cri-docker.service
# Without a Docker Engine cri-dockerd exits right after starting; that's expected here.
as_root systemctl start cri-docker.service || true

as_root tee /etc/sysctl.d/99-cri.conf >/dev/null <<'CONF'
net.bridge.bridge-nf-call-iptables = 1
net.ipv6.conf.all.forwarding = 1
net.ipv4.ip_forward = 1
net.netfilter.nf_conntrack_max = 131072
CONF
as_root sysctl --system >/dev/null || true
# Make sure the live values match even if another file overrides one of them.
as_root sysctl -qw net.bridge.bridge-nf-call-iptables=1 net.ipv6.conf.all.forwarding=1 \
  net.ipv4.ip_forward=1 net.netfilter.nf_conntrack_max=131072
sysctl net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding \
  net.ipv4.ip_forward net.netfilter.nf_conntrack_max
systemctl is-enabled cri-docker.service
