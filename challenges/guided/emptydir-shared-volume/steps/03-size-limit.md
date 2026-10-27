# Hit the limit

Try to write **100 MiB** into the 64Mi volume:

```bash
kubectl -n emptydir-lab exec ramdisk -- dd if=/dev/zero of=/cache/big bs=1M count=100
# dd: error writing '/cache/big': No space left on device
kubectl -n emptydir-lab exec ramdisk -- du -sh /cache
kubectl -n emptydir-lab get pod ramdisk        # still Running
```

Because the tmpfs is sized to `sizeLimit`, the write simply fails with `ENOSPC` and the Pod
keeps running. For a **disk-backed** emptyDir there is no filesystem limit: kubelet measures
usage periodically and **evicts the whole Pod** once it exceeds `sizeLimit`. Either way a
runaway writer can't fill the node — which is exactly why you set a limit.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n emptydir-lab exec ramdisk -- dd if=/dev/zero of=/cache/big bs=1M count=100
```
The command exits non-zero — that's expected.
