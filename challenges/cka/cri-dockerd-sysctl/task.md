# Task

`{{CONTROLPLANE}}` is being prepared to run containers through Docker's CRI shim. Work on
`{{CONTROLPLANE}}`.

1. Install the Debian package `~/cri-dockerd.deb` using **dpkg**
2. **Enable** and **start** the `cri-docker` service
3. Set the following kernel parameters, and make them **persist across reboots**:

| Parameter | Value |
|---|---|
| `net.bridge.bridge-nf-call-iptables` | `1` |
| `net.ipv6.conf.all.forwarding` | `1` |
| `net.ipv4.ip_forward` | `1` |
| `net.netfilter.nf_conntrack_max` | `131072` |

> If this node has no Docker Engine, `cri-docker` can't stay running after you start it.
> That's expected here — it is graded as *enabled and started*.

Docs: Setup → Production environment → Container Runtimes
