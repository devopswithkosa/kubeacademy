# Allow exactly frontend → backend on port 80

Create a NetworkPolicy **`allow-frontend-to-backend`** in `netpol-lab`:

- applies to Pods with `app=backend`
- allows ingress **from** Pods with `app=frontend`
- only on **TCP port 80**

```bash
kubectl -n netpol-lab exec deploy/frontend -- curl -s -m 3 http://backend | head -4   # works
kubectl -n netpol-lab exec intruder        -- curl -s -m 3 http://backend             # times out
```

The port is the **Pod's** port (`targetPort`), not the Service port — policies are evaluated
after the Service has been translated to a Pod IP.

<!-- solution -->
```bash
kubectl -n netpol-lab apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend-to-backend
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: frontend
    ports:
    - protocol: TCP
      port: 80
YAML
```
