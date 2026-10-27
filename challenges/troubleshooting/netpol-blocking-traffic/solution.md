# Solution

1. Diagnose:

```bash
kubectl -n {{FRONT_NS}} exec deploy/{{FRONTEND}} -- curl -s -m 5 http://{{BACKEND}}.{{BACK_NS}}   # times out
kubectl -n {{BACK_NS}} get networkpolicy
kubectl -n {{BACK_NS}} describe networkpolicy {{POLICY}}
kubectl -n {{FRONT_NS}} get pods --show-labels         # app={{FRONTEND}}
kubectl -n {{BACK_NS}} get svc {{BACKEND}} -o wide      # 80 -> targetPort 80
```

One value in the rule doesn't match reality — either the allowed Pod label
(`app={{SITE}}-front-end` instead of `app={{FRONTEND}}`) or the allowed port (8080 instead of
the container port 80).

2. Fix only that value:

```bash
kubectl -n {{BACK_NS}} edit networkpolicy {{POLICY}}
#  ingress:
#  - from:
#    - namespaceSelector:
#        matchLabels:
#          kubernetes.io/metadata.name: {{FRONT_NS}}
#      podSelector:
#        matchLabels:
#          app: {{FRONTEND}}
#    ports:
#    - protocol: TCP
#      port: 80
```

3. Verify:

```bash
kubectl -n {{FRONT_NS}} exec deploy/{{FRONTEND}} -- curl -s -o /dev/null -w '%{http_code}\n' -m 5 http://{{BACKEND}}.{{BACK_NS}}   # 200
```

**Why:** once a NetworkPolicy selects the backend Pods, only traffic that some rule allows
gets in. A rule matches only if the source matches **and** the destination port matches.
NetworkPolicy ports refer to the Pod's port (the `targetPort`), not the Service port; and
`namespaceSelector` + `podSelector` in the same `from` item are ANDed — so keeping both and
fixing the wrong value is the least permissive fix. Deleting the policy or dropping a selector
"works" but opens the backend to everyone.

Docs: https://kubernetes.io/docs/concepts/services-networking/network-policies/
