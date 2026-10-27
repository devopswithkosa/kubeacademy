# Solution

```bash
kubectl -n {{NS}} get pods,pvc
# {{DEPLOY}}-...   0/1 Pending       {{PVC}}   Pending   {{BAD_SC}}
kubectl -n {{NS}} describe pvc {{PVC}}
# storageclass.storage.k8s.io "{{BAD_SC}}" not found
kubectl get storageclass        # local-path (default)
```

The claim asks for a StorageClass that doesn't exist. `storageClassName` is immutable, so
the PVC has to be recreated. Stop the Pod first (it holds the claim), then recreate it:

```bash
kubectl -n {{NS}} get pvc {{PVC}} -o yaml > pvc.yaml
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas=0
kubectl -n {{NS}} delete pvc {{PVC}}
```

Edit `pvc.yaml`: set `storageClassName: local-path` (or delete the line — the default class
is then filled in), and remove `status`, `uid`, `resourceVersion`, `creationTimestamp` and
the `volume.*` annotations. Then:

```bash
kubectl apply -f pvc.yaml
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas=1
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
kubectl -n {{NS}} get pvc        # Bound
```

**Why:** dynamic provisioning is done by the provisioner named in the claim's StorageClass.
A missing class means no provisioner ever acts, so the claim stays Pending and so does every
Pod that mounts it. `local-path` uses `WaitForFirstConsumer`, so the claim only binds once
a Pod using it is scheduled — that's why the Deployment must be scaled back up.

Docs: https://kubernetes.io/docs/concepts/storage/persistent-volumes/#class-1
