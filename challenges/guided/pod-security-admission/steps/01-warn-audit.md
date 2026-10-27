# Dry-run first, then warn and audit

Before enforcing anything, ask the API server what *would* break:

```bash
kubectl label --dry-run=server --overwrite namespace psa-lab \
  pod-security.kubernetes.io/enforce=restricted
# Warning: existing pods in namespace "psa-lab" violate the new PodSecurity enforce level ...
```

Now turn on the non-blocking modes — `warn` and `audit` at level `restricted`:

```bash
kubectl label namespace psa-lab \
  pod-security.kubernetes.io/warn=restricted \
  pod-security.kubernetes.io/audit=restricted
kubectl -n psa-lab rollout restart deployment web    # works, but prints a Warning
```

`warn` shows the violation to whoever applies the workload; `audit` records it in the API audit
log. Nothing is rejected yet — this is how you find offenders in a live namespace.

<!-- solution -->
```bash
kubectl label namespace psa-lab \
  pod-security.kubernetes.io/warn=restricted \
  pod-security.kubernetes.io/audit=restricted
```
