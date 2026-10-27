# Add a readiness probe

Add a **readinessProbe** to the `api` container:

- HTTP GET on path `/`, port `80`
- check every **5** seconds (`periodSeconds: 5`)

```bash
kubectl -n probes-lab edit deployment api
```

Then run `lab check`.

<!-- solution -->
```yaml
        readinessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 5
```

Place it under `containers[0]`, at the same level as `image:`.
