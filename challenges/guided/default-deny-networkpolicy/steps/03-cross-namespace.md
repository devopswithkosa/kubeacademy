# Allow the monitoring namespace — the AND/OR trap

The `prober` Pod in namespace `netpol-lab-mon` must also reach `backend` on port 80. But the
`fake-prober` Pod in `netpol-lab` (same `app=prober` label!) must **not**.

Create NetworkPolicy **`allow-monitoring`** for `app=backend` with ONE `from` element that has
**both** a `namespaceSelector` and a `podSelector`:

```yaml
  ingress:
  - from:
    - namespaceSelector:                 # no "-" before podSelector:
        matchLabels:                     # both selectors in ONE element = AND
          kubernetes.io/metadata.name: netpol-lab-mon
      podSelector:
        matchLabels:
          app: prober
```

If you put a `-` in front of `podSelector`, you get **two** elements = OR: "any Pod in
netpol-lab-mon" **or** "any `app=prober` Pod in *this* namespace" — and `fake-prober` gets in.
This one character is the most common NetworkPolicy bug.

```bash
kubectl -n netpol-lab-mon exec prober     -- curl -s -m 3 http://backend.netpol-lab | head -4  # works
kubectl -n netpol-lab     exec fake-prober -- curl -s -m 3 http://backend                     # times out
```

`kubernetes.io/metadata.name` is set automatically on every namespace, so you never need to
label namespaces yourself just to select them by name.

<!-- solution -->
```bash
kubectl -n netpol-lab apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-monitoring
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: netpol-lab-mon
      podSelector:
        matchLabels:
          app: prober
    ports:
    - protocol: TCP
      port: 80
YAML
```
