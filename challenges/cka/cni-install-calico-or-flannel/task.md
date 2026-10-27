# Task

> **Practice only — this lab replaces the cluster's network plugin.** Setup removes the
> pre-installed Cilium CNI from `{{CONTROLPLANE}}` and `{{WORKER}}`. Pods that need a Pod
> network stay in `ContainerCreating` until you install a new CNI. When you are done (pass or
> fail), **restart your Killercoda session** to get a clean cluster back.

The cluster currently has no working CNI. Install and configure **one** of the following,
so that it meets **all** the requirements below.

- **Flannel v0.26.1**, using the manifest
  `https://github.com/flannel-io/flannel/releases/download/v0.26.1/kube-flannel.yml`
- **Calico v3.28.2**, using the operator manifest
  `https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml`
  (plus its custom resources)

The CNI you choose must:

1. Be installed from the manifest above
2. Let Pods communicate with each other, including across nodes
3. Support **NetworkPolicy enforcement**

When you are finished, every node must be `Ready` and CoreDNS must be running.

Docs: Concepts → Cluster Administration → Networking / Addons
