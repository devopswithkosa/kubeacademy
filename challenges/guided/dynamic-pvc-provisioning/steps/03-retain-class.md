# A StorageClass that keeps your data

`reclaimPolicy` is set on the StorageClass and copied to every PV it creates. Create:

1. A StorageClass **`local-retain`**: provisioner `rancher.io/local-path`,
   **`reclaimPolicy: Retain`**, `volumeBindingMode: WaitForFirstConsumer`. Do **not** make it
   the default.
2. A PVC **`keep`** in `pvc-lab`: `ReadWriteOnce`, 100Mi, `storageClassName: local-retain`.
3. A Pod **`keeper`** (busybox:1.36, `sleep 3600`) that mounts `keep` at `/data`.

```bash
kubectl get pv -o custom-columns=NAME:.metadata.name,CLAIM:.spec.claimRef.name,POLICY:.spec.persistentVolumeReclaimPolicy
```

Use `Retain` for anything you can't afford to lose by a mistyped `kubectl delete pvc`. Also
note what you **can't** do here: `local-path` does not support volume expansion, so it has no
`allowVolumeExpansion: true` — growing a PVC only works when the class and its CSI driver
support it.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-retain
provisioner: rancher.io/local-path
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: keep
  namespace: pvc-lab
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: local-retain
  resources:
    requests:
      storage: 100Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: keeper
  namespace: pvc-lab
spec:
  containers:
  - name: keeper
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: keep
```
