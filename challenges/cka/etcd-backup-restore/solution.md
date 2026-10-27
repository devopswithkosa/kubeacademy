# Solution

1. Take the snapshot (the flags come from `/etc/kubernetes/manifests/etcd.yaml`):

```bash
mkdir -p "$(dirname {{SNAP}})"
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save {{SNAP}}

etcdutl snapshot status {{SNAP}} -w table
```

2. Simulate the accident:

```bash
kubectl delete namespace {{MARKER}}
```

3. Restore into a new directory (it must not exist yet):

```bash
etcdutl snapshot restore {{SNAP}} --data-dir {{DATADIR}}
```

4. Point the etcd static Pod at the restored data. Edit the `etcd-data` volume:

```bash
vi /etc/kubernetes/manifests/etcd.yaml
```

```yaml
  volumes:
  - hostPath:
      path: {{DATADIR}}        # was /var/lib/etcd
      type: DirectoryOrCreate
    name: etcd-data
```

5. The kubelet notices the change and recreates etcd (the API server reconnects on its own):

```bash
watch crictl ps            # etcd and kube-apiserver Running again
kubectl get ns {{MARKER}}  # back from the snapshot
```

**Why:** a snapshot is a point-in-time copy of the whole keyspace, so everything deleted after it
was taken comes back. `etcdutl snapshot restore` builds a fresh data directory (new cluster ID and
member) from the file. Only the `hostPath` has to change: inside the container the data still
appears at `/var/lib/etcd`, which is what `--data-dir` points at. On etcd 3.6, `snapshot restore`
and `snapshot status` exist only in `etcdutl`, not in `etcdctl`.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#backing-up-an-etcd-cluster
