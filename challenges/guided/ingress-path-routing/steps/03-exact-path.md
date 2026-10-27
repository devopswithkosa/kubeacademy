# Prefix vs Exact

`pathType` decides how a path matches:

- **Prefix** matches whole path *elements*: `/app1` matches `/app1` and `/app1/x`,
  but **not** `/app1foo`.
- **Exact** matches only that exact path.

Try it:

```bash
curl -s -o /dev/null -w '%{http_code}\n' -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app1/x    # 200
curl -s -o /dev/null -w '%{http_code}\n' -H "Host: apps.lab.local" http://$WORKER_IP:$HTTP_PORT/app1foo   # 404
```

Now add a third path to `apps`: **`/version`** with **`pathType: Exact`** → Service `app2`
port 80. Afterwards `/version` returns app2 and `/version/x` returns **404** — the controller's
default backend answers anything no rule matches.

Prefer `Prefix` or `Exact`; `ImplementationSpecific` behaves differently from controller to
controller.

Then run `lab check`.

<!-- solution -->
Add under `spec.rules[0].http.paths`:

```yaml
      - path: /version
        pathType: Exact
        backend:
          service:
            name: app2
            port:
              number: 80
```
