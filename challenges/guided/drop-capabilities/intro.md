# Why this matters

Linux splits root's power into ~40 **capabilities** (`CAP_CHOWN`, `CAP_NET_RAW`,
`CAP_SYS_ADMIN`…). Container runtimes grant a default set of about 14 of them to every
container — including `CAP_NET_RAW` (craft packets, ARP-spoof neighbours) and `CAP_SETUID`.
Most apps need **none**.

The hardening pattern:

```yaml
securityContext:
  allowPrivilegeEscalation: false   # no setuid binaries / no gaining privileges via exec
  capabilities:
    drop: ["ALL"]
    add: ["NET_BIND_SERVICE"]       # only if the app really must bind a port < 1024
```

Everything happens in the `caps-lab` namespace:

- Deployment `web` — stock `nginx:1.27-alpine` (root, port 80)
- Deployment `legacy` — a busybox `httpd` that must listen on port 80, running as root
