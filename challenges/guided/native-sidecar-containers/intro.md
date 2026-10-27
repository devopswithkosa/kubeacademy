# Why this matters

Sidecars (log shippers, proxies, config reloaders) used to be "just another container" in the
Pod. That has two classic problems: there is **no start order** (the app may log before the
shipper is up), and a sidecar that never exits keeps a **Job from ever completing**.

Since Kubernetes 1.29 (GA in 1.33) a *native sidecar* is an entry in `initContainers` with
`restartPolicy: Always`. It starts **before** the app containers, keeps running alongside them,
is restarted if it dies, and is stopped automatically **after** the main containers finish.

Everything happens in the `sidecar-lab` namespace:

- Deployment `web` — nginx writing its access log to a shared `emptyDir` at `/var/log/nginx`
- Job `batch-regular` — a worker plus a log shipper added as a *regular* container
