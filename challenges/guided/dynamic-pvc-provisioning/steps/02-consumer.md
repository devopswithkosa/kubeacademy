# Give it a consumer

Create a Pod named **`writer`** in `pvc-lab`:

- image `busybox:1.36`
- mounts PVC `data` at **`/data`**
- command: `sh -c 'echo hello > /data/hello.txt; sleep 3600'`

```bash
kubectl -n pvc-lab get pvc data -w     # Pending -> Bound within seconds
kubectl get pv                         # a new PV named pvc-<uid>, CLAIM pvc-lab/data
kubectl -n pvc-lab get pod writer -o wide
kubectl get pv $(kubectl -n pvc-lab get pvc data -o jsonpath='{.spec.volumeName}') \
  -o jsonpath='{.spec.nodeAffinity}{"\n"}'
```

The scheduler picked a node for the Pod first, *then* the provisioner created the volume on that
node. The PV carries **node affinity**, so this data now pins every future consumer to that node
— a real trade-off of node-local storage.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: writer
  namespace: pvc-lab
spec:
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh", "-c", "echo hello > /data/hello.txt; sleep 3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: data
```
