# Make web compliant

Fix the Deployment so its Pods pass `restricted`:

- image `nginxinc/nginx-unprivileged:1.27-alpine`, `containerPort: 8080` (stock nginx needs root)
- Pod securityContext: `runAsNonRoot: true`, `seccompProfile.type: RuntimeDefault`
- container securityContext: `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`

Check before you apply — server-side dry-run runs admission without creating anything:

```bash
kubectl -n psa-lab apply -f web.yaml --dry-run=server
kubectl -n psa-lab apply -f web.yaml
kubectl -n psa-lab rollout status deployment web
```

Takeaways: label every namespace (cluster default via the `PodSecurity` admission config,
`baseline` at minimum); roll out with `warn`/`audit` before `enforce`; system namespaces that
truly need privileges get `privileged` explicitly, so it's a visible decision.

<!-- solution -->
```bash
kubectl -n psa-lab apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 1
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports:
        - containerPort: 8080
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: ["ALL"]
YAML
```
