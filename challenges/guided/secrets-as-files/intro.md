# Why this matters

A Kubernetes Secret is only as secret as the way you use it:

- the values are **base64-encoded, not encrypted** — anyone who can `get` the Secret can read it
  (encryption at rest in etcd and tight RBAC are separate, cluster-level measures)
- secrets in **environment variables** leak easily: they're inherited by every child process,
  dumped by crash reporters and debug endpoints, and visible to anyone who can `exec` into the
  container and run `env`
- secrets in **files** (a `secret` volume) live in a memory-backed tmpfs, can be restricted
  with file permissions, and are updated in place when the Secret is rotated

Everything in this lab happens in the `secrets-lab` namespace. A Secret `db-creds` and a
Deployment `app` exist; the app currently gets the password as the env var `DB_PASSWORD`.
