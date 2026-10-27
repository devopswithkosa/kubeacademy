# Solution

1. Allow only TLS 1.3 and roll the Pods:

```bash
kubectl -n {{NS}} edit cm secure-site-nginx
#   ssl_protocols TLSv1.3;
kubectl -n {{NS}} rollout restart deploy secure-site
kubectl -n {{NS}} rollout status deploy secure-site
```

2. Add the Service IP to `/etc/hosts`:

```bash
IP=$(kubectl -n {{NS}} get svc secure-site -o jsonpath='{.spec.clusterIP}')
echo "$IP {{HOST}}" >> /etc/hosts
```

3. Verify:

```bash
curl -vk --tls-max 1.2 https://{{HOST}}   # alert protocol version -> fails
curl -vk --tlsv1.3 https://{{HOST}}      # Hello over TLS 1.3
```

**Why:** `ssl_protocols` lists the TLS versions nginx will negotiate. The ConfigMap is mounted
with `subPath`, and subPath mounts are never refreshed — even a ConfigMap mounted as a whole
directory would update the file but nginx wouldn't reload it. Restarting the rollout creates
Pods that read the new file at start-up. `--tls-max 1.2` caps the client at 1.2, so the
handshake fails once the server only offers 1.3.

Docs: https://kubernetes.io/docs/concepts/configuration/configmap/#mounted-configmaps-are-updated-automatically
