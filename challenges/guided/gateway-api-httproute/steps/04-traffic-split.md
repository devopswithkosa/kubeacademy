# Canary with weighted backends

Header-based canaries are great for testers; for real users you shift a **percentage** of
traffic. In the Gateway API that's just `weight` on `backendRefs` — no annotations needed.

Change rule 2 (the catch-all) of HTTPRoute `store` so it sends **90%** to `store-v1` and
**10%** to `store-v2`. Keep rule 1 (the `x-canary` header rule) as it is.

```bash
kubectl -n gw-lab edit httproute store
kubectl -n gw-lab get httproute store -o jsonpath='{.spec.rules[*].backendRefs}' ; echo
```

Weights are relative, not percentages: `9`/`1` is the same split as `90`/`10`. A weight of `0`
keeps a backend in the rule but sends it nothing — handy for rolling back instantly. Roll a
canary forward by editing the weights (10 → 50 → 100), and roll back by setting them back.

Then run `lab check`.

<!-- solution -->
Replace the backendRefs of the catch-all rule:

```yaml
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: store-v1
      port: 80
      weight: 90
    - name: store-v2
      port: 80
      weight: 10
```
