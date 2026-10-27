# Task

Before a risky change on `{{CONTROLPLANE}}`, the team wants a tested etcd backup. You will take
a snapshot, simulate an accident, and recover from the snapshot.

etcd runs as a static Pod on `{{CONTROLPLANE}}` and listens on `https://127.0.0.1:2379`. Its
certificates are in `/etc/kubernetes/pki/etcd/`.

1. Take a snapshot of the running etcd and save it to **`{{SNAP}}`**.
2. **After** the snapshot is saved, delete the namespace **`{{MARKER}}`** (this is the "accident").
3. Restore the snapshot into the **new** data directory **`{{DATADIR}}`**.
   Do not delete or overwrite the current data directory.
4. Reconfigure the etcd static Pod so that it uses **`{{DATADIR}}`** as its data directory.
5. The API server must be healthy again and namespace `{{MARKER}}` must be back.

> `etcdctl` and `etcdutl` are installed in `/usr/local/bin`. While etcd restarts, `kubectl` may
> fail for a minute or two; use `crictl` to watch the containers.

Docs: Tasks → Administer a Cluster → Operating etcd clusters for Kubernetes
