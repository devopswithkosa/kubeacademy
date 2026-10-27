# Use an image that needs no capabilities

Instead of adding capabilities back for nginx, use an image that doesn't need them:
**`nginxinc/nginx-unprivileged:1.27-alpine`** runs as UID 101 and listens on **8080**.

Change the `web` container's image to it and `containerPort` to `8080`; keep
`drop: ["ALL"]` and `allowPrivilegeEscalation: false`.

```bash
kubectl -n caps-lab set image deployment/web web=nginxinc/nginx-unprivileged:1.27-alpine
kubectl -n caps-lab rollout status deployment web
kubectl -n caps-lab exec deploy/web -- grep Cap /proc/1/status
kubectl -n caps-lab exec deploy/web -- wget -qO- http://localhost:8080 | head -4
```

Every set is now `0000000000000000`. Note that for a non-root process `CapEff` is already 0
even *without* `drop: ALL` — but `CapBnd` would still hold the default set, and a setuid binary
or a privilege-escalation bug could pick those up again. `drop: ALL` +
`allowPrivilegeEscalation: false` close that door.

<!-- solution -->
```bash
kubectl -n caps-lab set image deployment/web web=nginxinc/nginx-unprivileged:1.27-alpine
kubectl -n caps-lab patch deployment web --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/containers/0/ports/0/containerPort","value":8080}]'
```
