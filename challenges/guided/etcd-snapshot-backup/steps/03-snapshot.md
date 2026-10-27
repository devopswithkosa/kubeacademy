# Take the snapshot

Save a snapshot to **`~/etcd-backup.db`**:

```bash
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save ~/etcd-backup.db
```

Then **verify** it — a backup you never checked is only a hope:

```bash
etcdutl snapshot status ~/etcd-backup.db -w table
# without etcdutl (deprecated, but works on 3.5):
ETCDCTL_API=3 etcdctl snapshot status ~/etcd-backup.db -w table
```

You see the hash, revision, total keys and size. In real life also copy the file **off the
node** (it contains every Secret in the cluster — store it encrypted), and automate it, for
example with a CronJob or systemd timer.

Then run `lab check`.

<!-- solution -->
```bash
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save ~/etcd-backup.db
etcdutl snapshot status ~/etcd-backup.db -w table
```
