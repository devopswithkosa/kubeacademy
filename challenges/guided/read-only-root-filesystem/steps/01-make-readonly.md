# Lock the root filesystem — and watch nginx break

Set `readOnlyRootFilesystem: true` in the **container** `securityContext` of `web`
(it's a container-level field; it does not exist on the Pod securityContext):

```bash
kubectl -n readonly-lab patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/securityContext",
   "value":{"readOnlyRootFilesystem":true}}]'
kubectl -n readonly-lab get pods -w
kubectl -n readonly-lab logs -l app=web --tail=5
```

The new Pod crash-loops: nginx can't create its PID file and temp directories —
`open() "/tmp/nginx.pid" failed (30: Read-only file system)`. That's the "find out where the app
writes" step every hardening exercise starts with.

<!-- solution -->
```bash
kubectl -n readonly-lab patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/securityContext",
   "value":{"readOnlyRootFilesystem":true}}]'
```
