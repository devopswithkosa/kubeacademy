# Add back exactly one capability

`legacy` must listen on port 80 and can't be changed. Harden it anyway:

1. In the `legacy` container's securityContext set `allowPrivilegeEscalation: false` and
   `capabilities.drop: ["ALL"]`. On many runtimes the Pod now crash-loops with
   `httpd: bind: Permission denied` — ports below 1024 need `CAP_NET_BIND_SERVICE`.
   (Some runtimes, e.g. containerd 2.x by default, allow unprivileged ports inside Pods via the
   `net.ipv4.ip_unprivileged_port_start` sysctl, so it may keep working.)
2. Add **only** `NET_BIND_SERVICE` back: `capabilities.add: ["NET_BIND_SERVICE"]`.

```bash
kubectl -n caps-lab edit deployment legacy
kubectl -n caps-lab rollout status deployment legacy
kubectl -n caps-lab exec deploy/legacy -- grep Cap /proc/1/status   # CapEff/CapBnd 0000000000000400
kubectl -n caps-lab exec deploy/legacy -- wget -qO- http://localhost:80
```

`0x400` is bit 10 — `CAP_NET_BIND_SERVICE` and nothing else. Caution: added capabilities only
take effect like this for **root** processes; for a non-root user the runtime doesn't set
*ambient* capabilities, so the cap ends up in the bounding set but not in `CapEff`. Prefer
changing the port (as in step 2) whenever you can.

<!-- solution -->
```yaml
      containers:
      - name: legacy
        image: busybox:1.36
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: ["ALL"]
            add: ["NET_BIND_SERVICE"]
```
