# Find the endpoint and certificates

Never guess the flags — read them from the static Pod manifest:

```bash
grep -E 'listen-client-urls|advertise-client-urls|cert-file|key-file|trusted-ca-file' \
  /etc/kubernetes/manifests/etcd.yaml
```

Map them to etcdctl flags:

| etcd flag | etcdctl flag |
|---|---|
| `--listen-client-urls` (use `https://127.0.0.1:2379`) | `--endpoints` |
| `--trusted-ca-file` | `--cacert` |
| `--cert-file` | `--cert` |
| `--key-file` | `--key` |

Test the connection, then save the member list to **`~/etcd-members.txt`**:

```bash
export ETCDCTL_API=3
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  endpoint health

etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  member list -w table > ~/etcd-members.txt
cat ~/etcd-members.txt
```

Without the certs you get `context deadline exceeded` or a TLS error — etcd only talks to
clients signed by its own CA. (`healthcheck-client.crt/.key` would work too.)

Then run `lab check`.

<!-- solution -->
```bash
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  member list -w table > ~/etcd-members.txt
```
