# Headless: DNS returns the Pods

Create a third Service named **`web-headless`** with **`clusterIP: None`**, selector `app=web`,
port 80.

```bash
kubectl -n svc-lab get svc web-headless          # CLUSTER-IP: None
kubectl -n svc-lab get pods -l app=web -o wide   # note the Pod IPs
kubectl -n svc-lab exec client -- nslookup web-headless.svc-lab.svc.cluster.local
```

This time DNS returns **three** A records — one per *ready* Pod — and no load balancing
happens in between. Compare with step 1:

| Service | DNS answer | Load balancing |
|---|---|---|
| ClusterIP | the VIP | yes, by kube-proxy / CNI |
| NodePort | the VIP (plus a port on every node) | yes |
| Headless | every ready Pod IP | no — the client chooses |

Use headless for StatefulSets (stable per-Pod names like `db-0.db`) and for clients that do
their own balancing (gRPC, databases, peer discovery).

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: Service
metadata:
  name: web-headless
  namespace: svc-lab
spec:
  clusterIP: None
  selector:
    app: web
  ports:
  - port: 80
```

`clusterIP` is immutable, so you can't turn an existing ClusterIP Service into a headless one —
create a new Service (or delete and recreate).
