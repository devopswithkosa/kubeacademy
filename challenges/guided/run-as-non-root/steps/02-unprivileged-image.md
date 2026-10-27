# Switch to an image built to run as non-root

Stock nginx needs root to bind port 80 and to switch its workers to the `nginx` user. Forcing
`runAsUser: 101` onto it just produces permission errors. The right fix is an image designed
for it: **`nginxinc/nginx-unprivileged:1.27-alpine`** runs as UID 101 and listens on **8080**.

Update `web`:

- image `nginxinc/nginx-unprivileged:1.27-alpine`, `containerPort: 8080`
- keep `runAsNonRoot: true` and add `runAsUser: 101`, `runAsGroup: 101` to the Pod securityContext

```bash
kubectl -n nonroot-lab edit deployment web
kubectl -n nonroot-lab rollout status deployment web
kubectl -n nonroot-lab exec deploy/web -- id
kubectl -n nonroot-lab exec deploy/web -- wget -qO- http://localhost:8080 | head -4
```

Setting `runAsUser` explicitly (instead of trusting the image's `USER`) documents intent and
keeps working if someone swaps the image for one that defaults to root.

<!-- solution -->
```yaml
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 101
        runAsGroup: 101
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports:
        - containerPort: 8080
```
