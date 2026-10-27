# Add a liveness probe — gently

Now add a **livenessProbe** to the same container:

- HTTP GET on `/`, port `80`
- `initialDelaySeconds: 10`, `periodSeconds: 10`, `failureThreshold: 3`

A liveness probe should be *more forgiving* than readiness: it only needs to catch a process
that is truly stuck. Restarting is expensive; removing a Pod from the Service is cheap.

<!-- solution -->
```yaml
        livenessProbe:
          httpGet:
            path: /
            port: 80
          initialDelaySeconds: 10
          periodSeconds: 10
          failureThreshold: 3
```
