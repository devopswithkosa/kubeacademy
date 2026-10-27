# Write down the restore procedure (don't run it!)

Restoring replaces the cluster's entire state, so you rehearse it on paper (or on a throw-away
cluster), not on the live one. A kubeadm restore looks like this:

1. **Restore the snapshot into a new data directory** — never over the live one:
   ```bash
   etcdutl snapshot restore ~/etcd-backup.db --data-dir /var/lib/etcd-from-backup
   ```
   (`etcdctl snapshot restore` with the same flags is the deprecated equivalent.)
2. **Point the etcd static Pod at it**: in `/etc/kubernetes/manifests/etcd.yaml` change the
   `etcd-data` **hostPath** from `/var/lib/etcd` to `/var/lib/etcd-from-backup`.
3. kubelet notices the changed manifest and **recreates the etcd Pod**. Wait until
   `crictl ps | grep etcd` shows it running and `kubectl get nodes` answers again (a minute
   or two; stopping the API server first by moving its manifest out of
   `/etc/kubernetes/manifests` avoids writes during the switch).
4. Verify the state: everything created after the snapshot is gone, everything before is back.

Write the exact **restore command** you would use in step 1 into **`~/etcd-restore.txt`** —
it must restore `~/etcd-backup.db` with `--data-dir` pointing to a **new** directory, not
`/var/lib/etcd`.

```bash
echo 'etcdutl snapshot restore ~/etcd-backup.db --data-dir /var/lib/etcd-from-backup' > ~/etcd-restore.txt
```

Takeaways: back up with `etcdctl snapshot save` + the certs from the manifest, verify with
`etcdutl snapshot status`, restore into a **new** `--data-dir` and repoint the static Pod.

Then run `lab check`.

<!-- solution -->
```bash
echo 'etcdutl snapshot restore ~/etcd-backup.db --data-dir /var/lib/etcd-from-backup' > ~/etcd-restore.txt
```
