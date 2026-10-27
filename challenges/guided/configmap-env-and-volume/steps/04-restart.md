# Roll out to pick up env changes

To apply new environment values the container has to start again. Do it the safe way — a
rolling restart, which replaces Pods gradually with the usual rollout guarantees:

```bash
kubectl -n config-lab rollout restart deployment app
kubectl -n config-lab rollout status deployment app
kubectl -n config-lab exec deploy/app -- printenv GREETING
```

`rollout restart` just stamps a `kubectl.kubernetes.io/restartedAt` annotation on the Pod
template. Tools like Helm or Kustomize do the same automatically by putting a **hash of the
ConfigMap** in the template (or in the ConfigMap's name), so every config change becomes a
normal, rollback-able rollout.

Takeaways:

- **env / envFrom**: read once at start → needs a rollout to change
- **volume**: updated live (not with `subPath`) → the app must re-read the file
- prefer explicit rollouts for config changes so they are visible and reversible

<!-- solution -->
```bash
kubectl -n config-lab rollout restart deployment app
```
