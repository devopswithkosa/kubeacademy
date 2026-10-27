# Prove liveness still protects you

The startup probe only covers boot. After that, the fast liveness probe is fully in charge —
so a real failure is still caught in ~15 seconds instead of waiting out a long initial delay.

Break the running app: delete nginx's index page so `GET /` returns `403`:

```bash
kubectl -n startup-lab exec deploy/slow -- rm /usr/share/nginx/html/index.html
kubectl -n startup-lab get pods -w
```

Within ~15 seconds liveness fails and the container is restarted. The restart gives it a fresh
filesystem (the file is back), the startup probe gates the 30-second boot again, and the Pod
returns to `1/1` — with `RESTARTS 1`.

When the Pod is back to `1/1 Running` with 1 restart, run `lab check`.

Takeaways:

- **startupProbe** = generous budget, once, at boot
- **livenessProbe** = strict, after boot; no huge `initialDelaySeconds`
- boot budget = `initialDelaySeconds + periodSeconds × failureThreshold`

<!-- solution -->
```bash
kubectl -n startup-lab exec deploy/slow -- rm /usr/share/nginx/html/index.html
```

Then wait ~50 seconds (15s to detect + 30s boot + startup probe).
