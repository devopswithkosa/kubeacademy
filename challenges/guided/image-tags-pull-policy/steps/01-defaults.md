# How imagePullPolicy is defaulted

Ask the API server (a server-side dry run applies all defaults but creates nothing) what
policy it would pick for an untagged image and for a pinned tag:

```bash
kubectl -n images-lab run x --image=busybox --dry-run=server \
  -o jsonpath='{.spec.containers[0].image} -> {.spec.containers[0].imagePullPolicy}{"\n"}'
kubectl -n images-lab run x --image=busybox:1.36 --dry-run=server \
  -o jsonpath='{.spec.containers[0].image} -> {.spec.containers[0].imagePullPolicy}{"\n"}'
```

- no tag or `:latest` → **Always** (contact the registry on every container start)
- any other tag → **IfNotPresent** (use the node's cached copy if there is one)

`Always` with `:latest` means every restart depends on the registry being reachable — and may
silently start new code. Now create a properly pinned Pod `pinned`:

```bash
kubectl -n images-lab run pinned --image=busybox:1.36 -- sleep 3600
```

<!-- solution -->
```bash
kubectl -n images-lab run pinned --image=busybox:1.36 -- sleep 3600
```
