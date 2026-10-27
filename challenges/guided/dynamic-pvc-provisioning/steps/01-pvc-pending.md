# A PVC that waits for its first consumer

Look at the default StorageClass first:

```bash
kubectl get storageclass          # (default) marker, VOLUMEBINDINGMODE, RECLAIMPOLICY
```

Create a PVC named **`data`** in `pvc-lab`: `ReadWriteOnce`, **200Mi**, and **no
`storageClassName`** so the default class is used.

```bash
kubectl -n pvc-lab get pvc data              # STATUS: Pending
kubectl -n pvc-lab describe pvc data         # "waiting for first consumer to be created before binding"
kubectl get pv                               # no PV yet
```

The claim is **Pending on purpose**: a local volume created on the wrong node would make the
Pod unschedulable later. Don't "fix" it — give it a consumer (next step). Notice that the API
server filled in `storageClassName` with the default class for you.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data
  namespace: pvc-lab
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 200Mi
```
