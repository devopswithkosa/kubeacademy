# Get etcdctl (and etcdutl)

You need the etcd client tools on {{CONTROLPLANE}}. Check first:

```bash
etcdctl version
etcdutl version
```

If they're missing, install them. Best: download the release that **matches the running etcd**
(it ships both `etcdctl` and `etcdutl`):

```bash
kubectl -n kube-system get pod -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}'; echo
# registry.k8s.io/etcd:3.5.21-0  ->  version v3.5.21
ETCD_VER=v3.5.21
ARCH=$(dpkg --print-architecture)        # amd64 or arm64
curl -sL https://github.com/etcd-io/etcd/releases/download/${ETCD_VER}/etcd-${ETCD_VER}-linux-${ARCH}.tar.gz \
  | tar xz -C /tmp
cp /tmp/etcd-${ETCD_VER}-linux-${ARCH}/etcdctl /tmp/etcd-${ETCD_VER}-linux-${ARCH}/etcdutl /usr/local/bin/
```

Alternative: `apt-get update && apt-get install -y etcd-client` — quick, but the distro
version can be older and may not include `etcdutl`; with etcdctl 3.3 you must also
`export ETCDCTL_API=3`.

`etcdctl` talks to a *running* etcd over the network; `etcdutl` works directly on files
(snapshot status/restore) and is the recommended tool for those since etcd 3.5.

When `etcdctl version` works, run `lab check`.

<!-- solution -->
```bash
ETCD_VER=v$(kubectl -n kube-system get pod -l component=etcd \
  -o jsonpath='{.items[0].spec.containers[0].image}' | sed 's/.*://; s/-.*//')
ARCH=$(dpkg --print-architecture)
curl -sL https://github.com/etcd-io/etcd/releases/download/${ETCD_VER}/etcd-${ETCD_VER}-linux-${ARCH}.tar.gz | tar xz -C /tmp
cp /tmp/etcd-${ETCD_VER}-linux-${ARCH}/etcd{ctl,utl} /usr/local/bin/
etcdctl version
```
