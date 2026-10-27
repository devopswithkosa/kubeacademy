# Solution

```bash
kubectl get ns {{CLIENT_NS}} {{DB_NS}} --show-labels     # kubernetes.io/metadata.name=...
kubectl -n {{CLIENT_NS}} get pods --show-labels
```

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{POLICY}}
  namespace: {{NS}}
spec:
  podSelector:
    matchLabels:
      app: {{APP}}
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - namespaceSelector:            # same list item as podSelector -> AND
        matchLabels:
          kubernetes.io/metadata.name: {{CLIENT_NS}}
      podSelector:
        matchLabels:
          role: {{ROLE}}
    ports:
    - protocol: TCP
      port: {{PORT}}
  egress:
  - ports:                          # DNS to any destination
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: {{DB_NS}}
    ports:
    - protocol: TCP
      port: {{DB_PORT}}
```

```bash
kubectl apply -f policy.yaml
kubectl -n {{CLIENT_NS}} exec deploy/client -- wget -qO- -T 3 http://{{APP}}.{{NS}}:{{PORT}}        # works
kubectl -n {{CLIENT_NS}} exec deploy/batch-runner -- wget -qO- -T 3 http://{{APP}}.{{NS}}:{{PORT}}  # times out
kubectl -n {{NS}} exec deploy/{{APP}} -- wget -qO- -T 3 http://db.{{DB_NS}}:{{DB_PORT}}             # works
kubectl -n {{NS}} exec deploy/{{APP}} -- wget -qO- -T 3 http://web.{{CLIENT_NS}}                    # times out
```

**Why:** listing both `Ingress` and `Egress` in `policyTypes` makes the selected Pods deny
everything in both directions that no rule allows. Putting `namespaceSelector` and
`podSelector` in the **same** `from` entry means "Pods with this label *in* that namespace";
two separate entries would mean "any Pod in that namespace **or** any `role={{ROLE}}` Pod in
`{{NS}}`". Without the DNS rule the Pods can no longer resolve `db.{{DB_NS}}`, which is the
most common mistake with egress policies. Policy ports are the Pod's ports (after the Service
has translated them), which is why they match the containers' ports here.

Docs: https://kubernetes.io/docs/concepts/services-networking/network-policies/
