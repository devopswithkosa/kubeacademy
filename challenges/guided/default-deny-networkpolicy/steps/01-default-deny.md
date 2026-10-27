# Deny all ingress in the namespace

Create a NetworkPolicy **`default-deny-ingress`** in `netpol-lab` that:

- selects **all** Pods (`podSelector: {}`)
- has `policyTypes: [Ingress]` and **no** `ingress` rules

```bash
kubectl -n netpol-lab apply -f deny.yaml
kubectl -n netpol-lab exec deploy/frontend -- curl -s -m 3 http://backend   # times out (exit 28)
```

An empty `podSelector` means "every Pod in this namespace", including Pods created later. With
`Ingress` listed but no rules, nothing may connect *in* — outbound traffic is unaffected
(that's what `Egress` is for; see the `egress-allow-dns-only` lab).

You can also test with a throw-away Pod:

```bash
kubectl -n netpol-lab run tmp --rm -it --restart=Never --image=curlimages/curl:8.10.1 \
  -- curl -s -m 3 http://backend
```

<!-- solution -->
```bash
kubectl -n netpol-lab apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
spec:
  podSelector: {}
  policyTypes:
  - Ingress
YAML
```
