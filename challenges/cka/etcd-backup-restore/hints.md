`etcdctl snapshot save` needs `--endpoints`, `--cacert`, `--cert` and `--key`. The values are in the
etcd static Pod manifest: `/etc/kubernetes/manifests/etcd.yaml`.
---
Restore with `etcdutl snapshot restore <file> --data-dir <new-dir>`. The target directory must not
exist yet. Check the file with `etcdutl snapshot status <file> -w table`.
---
In `etcd.yaml`, change the `hostPath.path` of the `etcd-data` volume from `/var/lib/etcd` to
`{{DATADIR}}`. The kubelet recreates the Pod by itself; wait with `watch crictl ps`.
