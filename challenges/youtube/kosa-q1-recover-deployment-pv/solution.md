# Solution

Look at the PV first — note its capacity, access mode and **storage class**:

```bash
kubectl get pv {{PV}}
kubectl get pv {{PV}} -o jsonpath='{.spec.storageClassName}{"\n"}'
```

Create the claim. `volumeName` pins it to the retained PV; `storageClassName` must match the PV's
class (leaving it out also works when the PV uses the cluster default):

```bash
cat <<'YAML' | kubectl apply -f -
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: {{DB}}
  namespace: {{NS}}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: local-path     # whatever the PV shows
  volumeName: {{PV}}
  resources:
    requests:
      storage: {{SIZE}}
YAML
```

Point the Deployment at it and apply:

```bash
sed -i 's/claimName: ""/claimName: {{DB}}/' ~/mariadb-deploy.yaml
kubectl apply -f ~/mariadb-deploy.yaml
kubectl -n {{NS}} rollout status deploy {{DB}}
kubectl -n {{NS}} get pvc,pods
kubectl get pv {{PV}}        # STATUS Bound, CLAIM {{NS}}/{{DB}}
```

**Why:** with `Retain`, deleting a PVC leaves the PV (and its data) behind in `Released` state with
a `claimRef` to the old claim. Once that `claimRef` is cleared the PV is `Available`, and a new
claim binds to it if access mode, size and storage class match. Setting `volumeName` makes the
binding explicit, so a dynamic provisioner can't hand you a fresh empty volume instead. With a
`WaitForFirstConsumer` class (like `local-path`) a claim without `volumeName` stays `Pending`
until the Pod is scheduled — that's expected.

Docs: https://kubernetes.io/docs/concepts/storage/persistent-volumes/#reserving-a-persistentvolume
