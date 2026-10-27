# Remove cluster-admin and give the app its own identity

See how bad it is:

```bash
kubectl auth can-i '*' '*' --as=system:serviceaccount:rbac-lab:default        # yes (!)
kubectl auth can-i delete nodes --as=system:serviceaccount:rbac-lab:default   # yes (!)
```

1. Delete the ClusterRoleBinding `rbac-lab-reporter-admin`.
2. Create a ServiceAccount **`reporter`** in `rbac-lab`.
3. Make the `reporter` Deployment use it.

```bash
kubectl delete clusterrolebinding rbac-lab-reporter-admin
kubectl -n rbac-lab create serviceaccount reporter
kubectl -n rbac-lab set serviceaccount deployment reporter reporter
```

Now each app's permissions are separate, and you can tell from the audit log *which* app made a
request (`system:serviceaccount:rbac-lab:reporter`).

<!-- solution -->
```bash
kubectl delete clusterrolebinding rbac-lab-reporter-admin
kubectl -n rbac-lab create serviceaccount reporter
kubectl -n rbac-lab set serviceaccount deployment reporter reporter
kubectl -n rbac-lab rollout status deployment reporter
```
