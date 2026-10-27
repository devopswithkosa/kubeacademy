# NodePort: reachable from outside the cluster

Create a second Service named **`web-nodeport`**:

- type **NodePort**, selector `app=web`
- `port: 80`, `targetPort: 80`, `nodePort: 30080`

`kubectl expose` can't pick the nodePort, so write the YAML (or expose and then
`kubectl edit`). Then call it from the control plane — outside any Pod — via the worker's IP:

```bash
export WORKER={{WORKER}}
WORKER_IP=$(kubectl get node $WORKER -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
curl -s http://$WORKER_IP:30080 | head -4
kubectl -n svc-lab get svc web-nodeport     # PORT(S) 80:30080/TCP
```

A NodePort Service still has a ClusterIP — NodePort is a ClusterIP with an extra door on every
node. The same port answers on **every** node, even one that runs none of the Pods. In
production you normally put a LoadBalancer or an Ingress/Gateway in front instead of exposing
node ports directly.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: Service
metadata:
  name: web-nodeport
  namespace: svc-lab
spec:
  type: NodePort
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080
```

```bash
kubectl apply -f web-nodeport.yaml
```
