The repository is configured in a file under `/etc/apt/sources.list.d/` (look for `pkgs.k8s.io`).
Change the minor version in its URL, then `apt-get update` and `apt-cache madison kubeadm`.
---
The packages are held: `apt-mark unhold kubeadm` before installing, `apt-mark hold` after.
Then `kubeadm upgrade plan` shows the exact `kubeadm upgrade apply vX.Y.Z` command.
---
After `kubeadm upgrade apply`: `kubectl drain {{CONTROLPLANE}} --ignore-daemonsets`, install the
same `kubelet` and `kubectl` version, `systemctl daemon-reload && systemctl restart kubelet`,
then `kubectl uncordon {{CONTROLPLANE}}`.
