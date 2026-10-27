# Why this matters

**Helm** packages an application as a **chart** (templates + default `values.yaml`) and installs
it as a **release**. Every install, upgrade and rollback is recorded as a numbered **revision**,
which gives you something plain `kubectl apply` doesn't: a history you can roll back to with one
command. Most third-party software (ingress controllers, monitoring, databases) is installed
this way.

A local chart has been generated for you with `helm create` in **`~/helm-lab/web`** (no remote
repository needed). Its image is pinned to `nginx:1.27-alpine`. Look around:

```bash
ls ~/helm-lab/web ~/helm-lab/web/templates
cat ~/helm-lab/web/values.yaml | head -30
helm template web ~/helm-lab/web | less
```

Everything happens in the `helm-lab` namespace. Cleanup uninstalls the release, deletes the
namespace and removes `~/helm-lab`.
