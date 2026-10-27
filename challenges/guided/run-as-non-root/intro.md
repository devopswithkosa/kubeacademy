# Why this matters

Most images still run as **root (UID 0)** by default. Inside a container that is less powerful
than root on the host, but it's one kernel bug or one misconfigured mount away from it — and
it lets an attacker modify anything in the container image.

The Pod `securityContext` lets you state your intent:

- `runAsNonRoot: true` — the kubelet refuses to start a container that would run as UID 0
- `runAsUser` / `runAsGroup` — the UID/GID the process runs as
- `fsGroup` — the group that owns mounted volumes, so a non-root process can write to them

Everything happens in the `nonroot-lab` namespace. Deployment `web` runs the stock
`nginx:1.27-alpine` image — as root.
