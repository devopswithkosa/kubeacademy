# Why this matters

If an attacker gets code execution in a container, the first thing they do is write something:
a web shell, a crypto miner, a modified binary. With `readOnlyRootFilesystem: true` the
container's image filesystem can't be written at all — the container becomes immutable.

Real apps still need *some* writable space (PID files, temp files, caches). The pattern is:
read-only root + small `emptyDir` volumes mounted exactly where the app must write.

Everything happens in the `readonly-lab` namespace. Deployment `web` runs
`nginxinc/nginx-unprivileged:1.27-alpine` (already non-root, port 8080).
