# Make a volume writable with fsGroup

A non-root process can't write to a volume owned by root. Add a scratch volume and let
Kubernetes set its group ownership:

- volume `data` (`emptyDir: {}`) mounted at `/data` in the `web` container
- Pod securityContext `fsGroup: 2000`

```bash
kubectl -n nonroot-lab edit deployment web
kubectl -n nonroot-lab exec deploy/web -- id              # groups now include 2000
kubectl -n nonroot-lab exec deploy/web -- ls -ld /data    # group 2000, setgid bit
kubectl -n nonroot-lab exec deploy/web -- touch /data/hello
```

The kubelet makes supported volumes group-owned by `fsGroup` and adds that GID to the process's
supplementary groups. For large volumes, `fsGroupChangePolicy: OnRootMismatch` avoids a slow
recursive `chown` on every mount.

<!-- solution -->
```yaml
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 101
        runAsGroup: 101
        fsGroup: 2000
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports:
        - containerPort: 8080
        volumeMounts:
        - name: data
          mountPath: /data
      volumes:
      - name: data
        emptyDir: {}
```
