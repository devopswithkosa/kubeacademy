# Solution

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: {{PV}}
spec:
  capacity:
    storage: {{SIZE}}
  accessModes: [{{ACCESS_MODE}}]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: {{SC_NAME}}
  hostPath:
    path: {{HOST_DIR}}
    type: DirectoryOrCreate
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: {{PVC}}
  namespace: {{NS}}
spec:
  accessModes: [{{ACCESS_MODE}}]
  storageClassName: {{SC_NAME}}      # without this the default StorageClass is used
  resources:
    requests:
      storage: {{SIZE}}
---
apiVersion: v1
kind: Pod
metadata:
  name: {{POD}}
  namespace: {{NS}}
spec:
  containers:
  - name: app
    image: nginx:1.27-alpine
    volumeMounts:
    - name: data
      mountPath: {{MOUNT}}
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: {{PVC}}
```

```bash
kubectl apply -f storage.yaml
kubectl get pv {{PV}}; kubectl -n {{NS}} get pvc {{PVC}}        # both Bound
kubectl -n {{NS}} exec {{POD}} -- sh -c 'echo {{FILE_TEXT}} > {{MOUNT}}/{{FILE_NAME}}'

# The file really lives on the node that runs the Pod:
kubectl -n {{NS}} get pod {{POD}} -o wide
ssh <node> cat {{HOST_DIR}}/{{FILE_NAME}}
```

**Why:** a claim binds to a PV only when the `storageClassName`, access mode and size match. A
PVC without `storageClassName` gets the **default** class (`local-path` here) and would be
provisioned a new volume instead, so the class name must be set on both sides. The name doesn't
have to exist as a StorageClass object for static binding. A `hostPath` volume is a directory
on whichever node runs the Pod; `type: DirectoryOrCreate` makes the kubelet create it.

Docs: https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/
