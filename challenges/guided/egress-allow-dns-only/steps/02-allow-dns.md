# Allow DNS — and only DNS

Create a NetworkPolicy **`allow-dns`** in `egress-lab`:

- applies to all Pods (`podSelector: {}`), `policyTypes: [Egress]`
- allows egress **to** Pods labelled `k8s-app=kube-dns` **in** namespace `kube-system`
  (one `to` element with both `namespaceSelector` and `podSelector` = AND)
- on **UDP 53 and TCP 53** (TCP is used for large responses — don't forget it)

```bash
kubectl -n egress-lab exec deploy/client -- nslookup backend.egress-lab.svc.cluster.local   # resolves
kubectl -n egress-lab exec deploy/client -- wget -qO- -T 3 http://backend                   # now: timed out
```

The error changed from *bad address* to *download timed out*: the name resolves, but the
connection itself is still denied. Selecting the DNS Pods (rather than allowing port 53 to
everywhere) stops DNS tunnelling to arbitrary external resolvers.

<!-- solution -->
```bash
kubectl -n egress-lab apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns
spec:
  podSelector: {}
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
YAML
```
