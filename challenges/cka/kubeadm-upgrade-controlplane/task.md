# Task

The control plane node `{{CONTROLPLANE}}` runs Kubernetes **{{FROM_VERSION}}**. Upgrade it to the
**latest patch release of Kubernetes v{{TO_MINOR}}** using `kubeadm`.

1. Point the node's `pkgs.k8s.io` apt repository at **v{{TO_MINOR}}** and upgrade the `kubeadm`
   package first.
2. Upgrade the control plane components with `kubeadm`.
3. Drain `{{CONTROLPLANE}}` before upgrading the kubelet.
4. Upgrade `kubelet` and `kubectl` on `{{CONTROLPLANE}}` to the same version and restart the kubelet.
5. `{{CONTROLPLANE}}` must end up **Ready** and **schedulable** again.

Do **not** upgrade `{{WORKER}}`.

> Practice only: this takes **~10 minutes** (image pulls, package downloads). `lab cleanup`
> cannot downgrade the cluster afterwards — start a fresh playground for a clean v{{FROM_VERSION}}.

Docs: Tasks → Administer a Cluster → Administration with kubeadm → Upgrading kubeadm clusters
