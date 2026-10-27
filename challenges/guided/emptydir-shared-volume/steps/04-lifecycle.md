# Container restart vs Pod deletion

Write a marker into the shared volume from the `web` container, then stop nginx so the
container exits and kubelet restarts it:

```bash
kubectl -n emptydir-lab exec shared -c web -- sh -c 'echo still-here > /usr/share/nginx/html/marker.txt'
kubectl -n emptydir-lab exec shared -c web -- nginx -s stop
kubectl -n emptydir-lab get pod shared -w          # RESTARTS goes to 1
kubectl -n emptydir-lab exec shared -c web -- cat /usr/share/nginx/html/marker.txt   # still-here
```

The **container** was replaced, but the **Pod** — and its emptyDir — stayed. Now imagine
`kubectl delete pod shared`: the volume would be wiped, and a new Pod (even with the same name)
starts with an empty directory. If data must outlive the Pod, use a PersistentVolumeClaim.

When `web` has restarted and the marker is still there, run `lab check`.

<!-- solution -->
```bash
kubectl -n emptydir-lab exec shared -c web -- sh -c 'echo still-here > /usr/share/nginx/html/marker.txt'
kubectl -n emptydir-lab exec shared -c web -- nginx -s stop
```
