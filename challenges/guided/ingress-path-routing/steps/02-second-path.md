# Add /app2 to the same Ingress

Add a second path to the **same** Ingress `apps`: **`/app2`** (`Prefix`) → Service `app2`
port 80.

```bash
kubectl -n ingress-lab edit ingress apps
curl -s -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app1
curl -s -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app2
curl -s -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app2/api/users   # still app2
```

One host, one entry point, many backends — this is the main reason to use an Ingress. Notice
the backend receives the **full original path** (`/app2/api/users`); ingress-nginx does not strip
the prefix unless you ask for it with its `rewrite-target` annotation.

Then run `lab check`.

<!-- solution -->
Add under `spec.rules[0].http.paths`:

```yaml
      - path: /app2
        pathType: Prefix
        backend:
          service:
            name: app2
            port:
              number: 80
```
