# Require non-root — and watch root nginx fail

Check who nginx's master process runs as:

```bash
kubectl -n nonroot-lab exec deploy/web -- id
# uid=0(root) gid=0(root)
```

Add `runAsNonRoot: true` to the **Pod** `securityContext` of `web`:

```bash
kubectl -n nonroot-lab patch deployment web \
  -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true}}}}}'
kubectl -n nonroot-lab get pods
```

The new Pod is stuck in `CreateContainerConfigError`:

```bash
kubectl -n nonroot-lab describe pod -l app=web | grep -i 'runAsNonRoot'
# Error: container has runAsNonRoot and image will run as root
```

`runAsNonRoot` doesn't *change* the user — it is a guard-rail. The kubelet checks the image's
user and refuses to start it. The old Pod keeps serving, because the rollout waits for the new
one to become Ready.

<!-- solution -->
```bash
kubectl -n nonroot-lab patch deployment web \
  -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true}}}}}'
```
