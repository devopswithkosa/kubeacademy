# Labels identify, annotations describe

Labels must be short (≤ 63 characters, restricted characters) because they are indexed and
used in selectors. Everything else — owners, runbook URLs, build info, tool config — belongs
in **annotations**. Try it:

```bash
kubectl -n labels-lab label deployment frontend runbook=https://wiki.example.com/shop   # rejected
```

Add two annotations to the `frontend` Deployment:

- `example.com/owner=team-shop`
- `example.com/runbook=https://wiki.example.com/shop/frontend`

```bash
kubectl -n labels-lab annotate deployment frontend \
  example.com/owner=team-shop example.com/runbook=https://wiki.example.com/shop/frontend
kubectl -n labels-lab describe deployment frontend | head -15
```

Takeaways:

- use the **app.kubernetes.io/** labels everywhere, consistently
- selectors are **immutable** on Deployments — choose them carefully, keep them small
- **labels** for identifying and selecting, **annotations** for everything else

<!-- solution -->
```bash
kubectl -n labels-lab annotate deployment frontend \
  example.com/owner=team-shop example.com/runbook=https://wiki.example.com/shop/frontend
```
