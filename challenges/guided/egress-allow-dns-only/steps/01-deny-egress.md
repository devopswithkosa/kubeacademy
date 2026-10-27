# Deny all egress — and break DNS

Create a NetworkPolicy **`default-deny-egress`** in `egress-lab` that selects **all** Pods
(`podSelector: {}`), has `policyTypes: [Egress]` and **no** `egress` rules.

```bash
kubectl -n egress-lab apply -f deny-egress.yaml
kubectl -n egress-lab exec deploy/client -- nslookup backend.egress-lab.svc.cluster.local
# ;; connection timed out; no servers could be reached
kubectl -n egress-lab exec deploy/client -- wget -qO- -T 3 http://backend
# wget: bad address 'backend'
```

`wget` fails with *bad address* — not a connection error. The app can't even resolve the name,
which is how this mistake usually shows up in production: "everything times out / unknown host".

<!-- solution -->
```bash
kubectl -n egress-lab apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-egress
spec:
  podSelector: {}
  policyTypes:
  - Egress
YAML
```
