# Solution

```bash
kubectl get sc            # note the class that is currently (default), e.g. local-path

kubectl apply -f - <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: {{SC_NAME}}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
EOF

kubectl patch storageclass {{SC_NAME}} \
  -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
kubectl patch storageclass local-path \
  -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
kubectl get sc
```

**Why:** the default StorageClass is chosen by the `DefaultStorageClass` admission plugin for
PVCs that don't name a class. If several classes are marked default, the newest one wins, which
is easy to get wrong — so un-mark the old one. `WaitForFirstConsumer` delays provisioning
until a Pod uses the claim, so a node-local volume is created on the node the Pod runs on.
Existing PVCs keep their class; only new ones are affected.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/change-default-storage-class/
