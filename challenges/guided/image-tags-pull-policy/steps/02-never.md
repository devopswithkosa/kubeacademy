# imagePullPolicy: Never

`Never` tells the kubelet to use only images already on the node — useful for air-gapped
nodes or images preloaded by node provisioning. If the image isn't there, the Pod can't start.

Create a Pod `never` using an old busybox tag that nobody has pulled on this cluster:

```bash
kubectl -n images-lab run never --image=busybox:1.35.0 --image-pull-policy=Never -- sleep 3600
kubectl -n images-lab get pod never
kubectl -n images-lab describe pod never | tail -3
```

It sits in **ErrImageNeverPull**. For normal clusters the best default is a pinned tag (or
digest) with `IfNotPresent`: fast restarts from cache, no registry dependency, and still
deterministic.

<!-- solution -->
```bash
kubectl -n images-lab run never --image=busybox:1.35.0 --image-pull-policy=Never -- sleep 3600
```
