# Route /app1 to app1

First, find the controller's entry point and confirm nothing is routed yet:

```bash
kubectl get ingressclass                                # "nginx" — use it in ingressClassName
kubectl -n ingress-nginx get svc ingress-nginx-controller   # 80:3xxxx/TCP is the HTTP NodePort
export WORKER={{WORKER}}
export WORKER_IP=$(kubectl get node $WORKER -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
export HTTP_PORT=$(kubectl -n ingress-nginx get svc ingress-nginx-controller \
  -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')
curl -s -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app1    # 404 from the controller
```

Create an Ingress named **`apps`** in `ingress-lab`:

- `ingressClassName: nginx`
- host **`apps.lab.local`**
- path **`/app1`**, `pathType: Prefix` → Service `app1` port 80

```bash
curl -s -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app1    # app1 (pod ...) path /app1
```

The `Host` header is how the controller picks the rule — real clients send it from the URL;
with `curl` against an IP you set it yourself. Always set `ingressClassName`: an Ingress no
controller claims is silently ignored.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n ingress-lab create ingress apps --class=nginx \
  --rule="apps.lab.local/app1*=app1:80"
```

(`/app1*` means `pathType: Prefix`; without the `*` it would be `Exact`.)

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: apps
  namespace: ingress-lab
spec:
  ingressClassName: nginx
  rules:
  - host: apps.lab.local
    http:
      paths:
      - path: /app1
        pathType: Prefix
        backend:
          service:
            name: app1
            port:
              number: 80
```
