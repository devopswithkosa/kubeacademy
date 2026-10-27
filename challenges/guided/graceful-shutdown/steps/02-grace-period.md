# Size the grace period

`terminationGracePeriodSeconds` is the hard deadline between SIGTERM and SIGKILL. It must be
**longer than your worst-case cleanup** — otherwise the job is killed half-way. It also bounds
how long a rollout or `kubectl drain` waits for the Pod, so don't make it absurdly large.

Our worker's real jobs can take up to 45 seconds to finish, so the default 30 is too short.
Set `terminationGracePeriodSeconds: 60` on the worker Pod template:

```bash
kubectl -n shutdown-lab patch deployment worker \
  -p '{"spec":{"template":{"spec":{"terminationGracePeriodSeconds":60}}}}'
kubectl -n shutdown-lab rollout status deployment worker
```

Note that it's a **Pod** field (`spec.template.spec`), not a container field, and that the
`preStop` hook (next step) runs *inside* the same budget.

<!-- solution -->
```bash
kubectl -n shutdown-lab patch deployment worker \
  -p '{"spec":{"template":{"spec":{"terminationGracePeriodSeconds":60}}}}'
```
