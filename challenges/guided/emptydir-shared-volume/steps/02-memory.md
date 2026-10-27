# A RAM-backed emptyDir with a size limit

Create a Pod named **`ramdisk`** in `emptydir-lab`:

- image `busybox:1.36`, command `sleep 3600`
- an `emptyDir` volume **`cache`** with **`medium: Memory`** and **`sizeLimit: 64Mi`**,
  mounted at **`/cache`**

```bash
kubectl -n emptydir-lab exec ramdisk -- df -h /cache     # Filesystem: tmpfs, Size: 64.0M
kubectl -n emptydir-lab exec ramdisk -- mount | grep cache
```

tmpfs is fast and never touches the node's disk (good for secrets or hot caches), but every
byte you write is **memory charged to the Pod**. Without `sizeLimit` the tmpfs can grow up to
the node's memory. With it, kubelet sizes the tmpfs to the limit (also capped by the Pod's
memory limit, if set).

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: ramdisk
  namespace: emptydir-lab
spec:
  volumes:
  - name: cache
    emptyDir:
      medium: Memory
      sizeLimit: 64Mi
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: cache
      mountPath: /cache
```
