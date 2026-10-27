The setting is nginx's `ssl_protocols` directive inside the ConfigMap's `nginx.conf` key: `kubectl -n {{NS}} edit cm secure-site-nginx`.
---
The ConfigMap is mounted with `subPath`, so the file inside a running Pod never changes. New Pods are needed: `kubectl -n {{NS}} rollout restart deploy secure-site`.
---
`kubectl -n {{NS}} get svc secure-site -o jsonpath='{.spec.clusterIP}'`, then append `<IP> {{HOST}}` to `/etc/hosts`.
