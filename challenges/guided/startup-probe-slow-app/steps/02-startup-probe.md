# Add a startupProbe

Add a **startupProbe** to the `app` container — same endpoint as liveness, but with a boot
budget of 60 seconds (`periodSeconds × failureThreshold`):

- HTTP GET on `/`, port `80`
- `periodSeconds: 5`, `failureThreshold: 12`

Keep the existing liveness probe exactly as it is — *don't* add a big `initialDelaySeconds`.

```bash
kubectl -n startup-lab edit deployment slow
kubectl -n startup-lab get pods -w       # new Pod: 0/1 for ~30s, then 1/1 with 0 restarts
```

While the startup probe is running, liveness and readiness are paused. Once it succeeds a single
time it never runs again for that container, and the strict liveness probe takes over.

When the new Pod is `1/1 Running` with 0 restarts, run `lab check`.

<!-- solution -->
```yaml
        startupProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 5
          failureThreshold: 12
```

Place it under `containers[0]`, next to `livenessProbe:`. Or as a one-liner:

```bash
kubectl -n startup-lab patch deploy slow --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/startupProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":5,"failureThreshold":12}}]'
```
