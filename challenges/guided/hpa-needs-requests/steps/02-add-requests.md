# Give the container a CPU request

Set resources on the `web` container:

- `requests.cpu: 20m` (anything from 10m to 50m is accepted)
- `limits.cpu: 100m`

```bash
kubectl -n hpa-lab set resources deployment web --requests=cpu=20m --limits=cpu=100m
kubectl -n hpa-lab get hpa web -w        # <unknown> turns into a real percentage
```

The new Pod rolls out, metrics-server scrapes it (every ~15s) and the HPA starts reporting a
value such as `cpu: 0%/50%`. A deliberately small request keeps the demo fast; in real life
size requests from observed usage (`kubectl top`), because utilization = usage ÷ request.

When TARGETS shows a number, run `lab check` (it waits up to 90s for the metric).

<!-- solution -->
```bash
kubectl -n hpa-lab set resources deployment web --requests=cpu=20m --limits=cpu=100m
```

Or in the Deployment:

```yaml
        resources:
          requests:
            cpu: 20m
          limits:
            cpu: 100m
```
