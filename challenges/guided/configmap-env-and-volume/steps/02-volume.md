# Consume the ConfigMap as files

Also mount `app-config` as a volume at **/etc/app** (keep the env vars from step 1). Each key
becomes a file:

```bash
kubectl -n config-lab edit deployment app
kubectl -n config-lab rollout status deployment app
kubectl -n config-lab exec deploy/app -- ls -la /etc/app
kubectl -n config-lab exec deploy/app -- cat /etc/app/GREETING
```

The "files" are symlinks into a hidden `..data` directory — that's how the kubelet swaps all
of them atomically when the ConfigMap changes. Don't mount with `subPath` if you want updates:
`subPath` mounts are never refreshed.

<!-- solution -->
```yaml
    spec:
      containers:
      - name: app
        volumeMounts:
        - name: config
          mountPath: /etc/app
      volumes:
      - name: config
        configMap:
          name: app-config
```

Or as a patch:

```bash
kubectl -n config-lab patch deployment app -p '{"spec":{"template":{"spec":{
  "volumes":[{"name":"config","configMap":{"name":"app-config"}}],
  "containers":[{"name":"app","volumeMounts":[{"name":"config","mountPath":"/etc/app"}]}]}}}}'
```
