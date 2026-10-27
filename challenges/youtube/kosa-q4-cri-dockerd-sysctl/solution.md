# Solution

```bash
dpkg -i ~/cri-dockerd.deb
systemctl enable --now cri-docker.service
systemctl status cri-docker.service --no-pager
```

```bash
cat <<'EOF' > /etc/sysctl.d/99-cri.conf
net.bridge.bridge-nf-call-iptables = 1
net.ipv6.conf.all.forwarding = 1
net.ipv4.ip_forward = 1
net.netfilter.nf_conntrack_max = 131072
EOF
sysctl --system
sysctl net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding \
       net.ipv4.ip_forward net.netfilter.nf_conntrack_max
```

**Why:** `cri-dockerd` translates the kubelet's CRI calls into Docker API calls, so the
kubelet can use Docker Engine as its runtime. Bridged Pod traffic has to pass through
iptables (`bridge-nf-call-iptables`) and nodes must route packets between interfaces
(`ip_forward`), otherwise Services and Pod networking break. `sysctl -w` only changes the
running kernel; files under `/etc/sysctl.d/` are re-applied at every boot.

Docs: https://kubernetes.io/docs/setup/production-environment/container-runtimes/#prerequisite-ipv4-forwarding-optional
