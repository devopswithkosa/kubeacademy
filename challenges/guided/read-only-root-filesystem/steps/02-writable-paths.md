# Give nginx writable scratch space

Mount `emptyDir` volumes only where nginx needs to write:

| Volume | mountPath | Used for |
|---|---|---|
| `tmp` | `/tmp` | PID file and request temp files (this image keeps them here) |
| `cache` | `/var/cache/nginx` | nginx cache — the stock `nginx` image writes its temp dirs here |

```bash
kubectl -n readonly-lab edit deployment web
kubectl -n readonly-lab rollout status deployment web
kubectl -n readonly-lab exec deploy/web -- wget -qO- http://localhost:8080 | head -4
```

An `emptyDir` lives as long as the Pod and is private to it, so nothing written there survives
a restart — which is exactly what you want for scratch data.

<!-- solution -->
```yaml
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports:
        - containerPort: 8080
        securityContext:
          readOnlyRootFilesystem: true
        volumeMounts:
        - name: tmp
          mountPath: /tmp
        - name: cache
          mountPath: /var/cache/nginx
      volumes:
      - name: tmp
        emptyDir: {}
      - name: cache
        emptyDir: {}
```
