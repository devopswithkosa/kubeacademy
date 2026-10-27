# Task

The cluster was moved to a new etcd setup over the weekend. Since then the
**kube-apiserver** on `{{CONTROLPLANE}}` won't come up and `kubectl` commands fail.

The migration notes say that during the change the API server was pointed at the
etcd **peer** port (2380) instead of the **client** port.

Bring the API server back so that `kubectl get nodes` works again.

> `kubectl` is down while you work on this — use `crictl` and the files on the node.
