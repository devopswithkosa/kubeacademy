# Allow client → backend only

Create a NetworkPolicy **`allow-client-to-backend`** in `egress-lab`:

- applies to Pods with `app=client`, `policyTypes: [Egress]`
- allows egress **to** Pods with `app=backend` on **TCP 80**

```bash
kubectl -n egress-lab exec deploy/client -- wget -qO- -T 3 http://backend | head -4   # works
kubectl -n egress-lab exec deploy/client -- wget -qO- -T 3 http://other               # times out
```

Want to see it with curl? A temporary Pod with the client's label gets the same policies:

```bash
kubectl -n egress-lab run curltest --rm -it --restart=Never --labels=app=client \
  --image=curlimages/curl:8.10.1 -- curl -s -m 3 http://backend
```

Remember that `backend` also needs an **ingress** allow if its namespace has a default-deny
ingress policy — egress and ingress are checked independently, at both ends.

Takeaways: default-deny egress per namespace, one shared `allow-dns` policy, then one small
egress policy per real dependency (Pod/namespace selectors inside the cluster, `ipBlock` for
external services).

<!-- solution -->
```bash
kubectl -n egress-lab apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-client-to-backend
spec:
  podSelector:
    matchLabels:
      app: client
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: backend
    ports:
    - protocol: TCP
      port: 80
YAML
```
