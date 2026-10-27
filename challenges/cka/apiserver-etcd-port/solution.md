# Solution

1. Confirm the API server is crash-looping and why:

```bash
crictl ps -a | grep kube-apiserver
crictl logs $(crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | tail
# ... dial tcp 127.0.0.1:2380: connection refused / authentication handshake failed
```

2. Fix the etcd client port in the static Pod manifest:

```bash
grep etcd-servers /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's/:2380/:2379/' /etc/kubernetes/manifests/kube-apiserver.yaml
```

3. The kubelet watches that folder and recreates the Pod. Wait ~30-60 seconds:

```bash
watch crictl ps --name kube-apiserver
kubectl get nodes
```

**Why:** etcd listens on **2379** for clients (like the API server) and **2380** for
peer traffic between etcd members. The peer port won't accept client connections.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/
