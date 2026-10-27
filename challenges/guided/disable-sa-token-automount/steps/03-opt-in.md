# Opt in only where the API is really needed

`api-client` also uses SA `web`. Restart it and it loses its token too:

```bash
kubectl -n automount-lab rollout restart deployment api-client
kubectl -n automount-lab rollout status deployment api-client
kubectl -n automount-lab exec deploy/api-client -- ls /var/run/secrets/kubernetes.io/serviceaccount
```

This app genuinely calls the API, so opt **this Pod** back in — the Pod spec wins over the
ServiceAccount:

```bash
kubectl -n automount-lab patch deployment api-client \
  -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":true}}}}'
```

Keep the SA at `false` so every *new* workload using it is safe by default.

Takeaways:

- set `automountServiceAccountToken: false` on ServiceAccounts (including `default`)
- opt in per Pod only for apps that call the API — and give those a minimal Role
- mounted tokens are short-lived and bound to the Pod; for anything else use
  `kubectl create token <sa>` rather than long-lived token Secrets

<!-- solution -->
```bash
kubectl -n automount-lab patch deployment api-client \
  -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":true}}}}'
kubectl -n automount-lab rollout status deployment api-client
```
