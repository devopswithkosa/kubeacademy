# Cap the scratch space

An unbounded `emptyDir` can fill the node's disk (it lives under `/var/lib/kubelet`). Give every
`emptyDir` in the `web` Pod a `sizeLimit` of **`64Mi`** — the kubelet evicts the Pod if it
writes more.

```bash
kubectl -n readonly-lab edit deployment web
kubectl -n readonly-lab rollout status deployment web
kubectl -n readonly-lab exec deploy/web -- touch /etc/nginx/evil.conf    # Read-only file system
```

Takeaways:

- `readOnlyRootFilesystem: true` on every container you can
- discover write paths from the crash logs, then mount `emptyDir`s exactly there
- bound them with `sizeLimit` (or `medium: Memory` for tmpfs, which counts against memory limits)

<!-- solution -->
```yaml
      volumes:
      - name: tmp
        emptyDir:
          sizeLimit: 64Mi
      - name: cache
        emptyDir:
          sizeLimit: 64Mi
```
