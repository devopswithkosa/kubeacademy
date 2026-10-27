# Solution

1. Diagnose — the Deployment exists, but nothing reacts to it:

```bash
kubectl -n {{NS}} get deploy,rs,pods            # 0/{{REPLICAS}}, no ReplicaSet, no Pods
kubectl -n kube-system get pods | grep controller-manager
# kube-controller-manager-{{CONTROLPLANE}}   0/1   CrashLoopBackOff / RunContainerError
kubectl -n kube-system describe pod kube-controller-manager-{{CONTROLPLANE}} | tail
kubectl -n kube-system logs kube-controller-manager-{{CONTROLPLANE}}
# either: stat /etc/kubernetes/controller-manager.cfg: no such file or directory
# or:     exec: "kube-controller-manger": executable file not found in $PATH
```

2. Fix the static Pod manifest — here it contains `{{BROKEN_TEXT}}`:

```bash
grep -nE 'controller-manager\.cfg|kube-controller-manger' /etc/kubernetes/manifests/kube-controller-manager.yaml
ls /etc/kubernetes/*.conf                       # controller-manager.conf is the real kubeconfig
vi /etc/kubernetes/manifests/kube-controller-manager.yaml
#   - kube-controller-manager
#   - --kubeconfig=/etc/kubernetes/controller-manager.conf
```

3. The kubelet recreates the Pod within ~30-60s, then the controllers catch up:

```bash
watch crictl ps --name kube-controller-manager
curl -k https://127.0.0.1:10257/healthz         # ok
kubectl -n {{NS}} get deploy,rs,pods            # {{REPLICAS}}/{{REPLICAS}}
```

**Why:** the API server only stores objects; the **kube-controller-manager** runs the control
loops (Deployment, ReplicaSet, Job, node lifecycle, ...) that turn them into other objects.
With it down, a new Deployment is saved but never gets a ReplicaSet, so no Pods are created.
On kubeadm it is a static Pod, and only `/etc/kubernetes/controller-manager.conf` is mounted
into it, so a wrong path or binary name makes it exit immediately.

Docs: https://kubernetes.io/docs/concepts/architecture/controller/
