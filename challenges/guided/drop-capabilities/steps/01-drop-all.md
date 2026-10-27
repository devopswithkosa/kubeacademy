# Inspect capabilities, then drop them all

Look at the capability sets of nginx's PID 1:

```bash
kubectl -n caps-lab exec deploy/web -- grep Cap /proc/1/status
# CapEff: 00000000a80425fb   <- effective: what the process can use right now
# CapBnd: 00000000a80425fb   <- bounding: the most it could ever get
```

Each hex digit is a bitmask of capabilities (decode with `capsh --decode=a80425fb` on a machine
that has it). That's the runtime's default set — far more than a web server needs.

Now add to the `web` container's `securityContext`:

- `allowPrivilegeEscalation: false`
- `capabilities.drop: ["ALL"]`

```bash
kubectl -n caps-lab patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/securityContext",
   "value":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}}]'
kubectl -n caps-lab get pods -l app=web
kubectl -n caps-lab logs -l app=web --tail=5
```

Stock nginx breaks: it runs as root but *relies on capabilities* — `CAP_CHOWN` for its temp
directories, `CAP_SETUID`/`CAP_SETGID` to switch workers to the `nginx` user (and, depending on
the runtime, `CAP_NET_BIND_SERVICE` for port 80). Root without capabilities is a weak root —
which is the point.

<!-- solution -->
```bash
kubectl -n caps-lab patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/securityContext",
   "value":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}}]'
```
