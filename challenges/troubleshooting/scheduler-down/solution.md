# Solution

1. Diagnose — the Pods have no node and no events, so nothing is scheduling them:

```bash
kubectl -n {{NS}} get pods -o wide              # Pending, NODE <none>
kubectl -n {{NS}} describe pod <pod> | tail     # Events: <none>
kubectl -n kube-system get pods | grep scheduler
# kube-scheduler-{{CONTROLPLANE}}   0/1   CrashLoopBackOff / RunContainerError
kubectl -n kube-system describe pod kube-scheduler-{{CONTROLPLANE}} | tail
kubectl -n kube-system logs kube-scheduler-{{CONTROLPLANE}}
# either: stat /etc/kubernetes/schedular.conf: no such file or directory
# or:     exec: "kube-schedular": executable file not found in $PATH
```

2. Fix the static Pod manifest on `{{CONTROLPLANE}}` — here it contains `{{BROKEN_TEXT}}`:

```bash
grep -n schedular /etc/kubernetes/manifests/kube-scheduler.yaml
ls /etc/kubernetes/*.conf                       # scheduler.conf is the real kubeconfig
sed -i 's/schedular/scheduler/g' /etc/kubernetes/manifests/kube-scheduler.yaml
```

3. The kubelet watches the folder and recreates the Pod (~30-60s):

```bash
watch crictl ps --name kube-scheduler
curl -k https://127.0.0.1:10259/healthz         # ok
kubectl -n {{NS}} get pods -o wide              # scheduled, Running
```

**Why:** the kube-scheduler is the only component that assigns Pods to nodes (it sets
`spec.nodeName` and records `FailedScheduling` events). On kubeadm clusters it runs as a
static Pod defined in `/etc/kubernetes/manifests/kube-scheduler.yaml`; a bad binary name or a
`--kubeconfig` path that doesn't exist (only `/etc/kubernetes/scheduler.conf` is mounted into
the container) makes it crash immediately, so already running Pods are fine but every new Pod
stays Pending. Don't work around it with `nodeName` — that skips scheduling for good.

Docs: https://kubernetes.io/docs/tasks/debug/debug-cluster/#a-general-overview-of-cluster-failure-modes
