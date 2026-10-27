# Solution

1. Switch the package repository to v{{TO_MINOR}} and upgrade kubeadm:

```bash
grep -rl pkgs.k8s.io /etc/apt/sources.list.d/          # usually kubernetes.list
sed -i 's#/v[0-9]\+\.[0-9]\+/deb#/v{{TO_MINOR}}/deb#' /etc/apt/sources.list.d/kubernetes.list
# only if apt complains about the key:
# curl -fsSL https://pkgs.k8s.io/core:/stable:/v{{TO_MINOR}}/deb/Release.key | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
apt-get update
apt-cache madison kubeadm                               # pick the newest {{TO_MINOR}}.x-*

apt-mark unhold kubeadm
apt-get install -y kubeadm='{{TO_MINOR}}.X-*'           # replace X with the latest patch
apt-mark hold kubeadm
kubeadm version -o short
```

2. Upgrade the control plane:

```bash
kubeadm upgrade plan
kubeadm upgrade apply v{{TO_MINOR}}.X -y
```

3. Drain, upgrade kubelet and kubectl, restart, uncordon:

```bash
kubectl drain {{CONTROLPLANE}} --ignore-daemonsets --delete-emptydir-data

apt-mark unhold kubelet kubectl
apt-get install -y kubelet='{{TO_MINOR}}.X-*' kubectl='{{TO_MINOR}}.X-*'
apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet

kubectl uncordon {{CONTROLPLANE}}
kubectl get nodes          # {{CONTROLPLANE}} Ready, VERSION v{{TO_MINOR}}.X
```

**Why:** each `pkgs.k8s.io` repository only carries one minor version, so a minor upgrade starts
by changing the repository URL. `kubeadm` is upgraded first because it drives the upgrade:
`kubeadm upgrade apply` rewrites the static Pod manifests (API server, controller manager,
scheduler, etcd) and the cluster config. The kubelet is a separate package and is only upgraded
after the node is drained, since restarting it on a new version can disturb running Pods.
`kubectl get nodes` shows the **kubelet** version, which is why that step is needed too.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/
