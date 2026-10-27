# Solution

```bash
# 1. Update the image (the container is called "nginx")
kubectl -n {{NS}} get deploy {{APP}} -o jsonpath='{.spec.template.spec.containers[*].name}{"\n"}'
kubectl -n {{NS}} set image deployment/{{APP}} nginx=nginx:{{NEW_TAG}}

# 2. Record why — the annotation is copied to the new revision's ReplicaSet
kubectl -n {{NS}} annotate deployment/{{APP}} kubernetes.io/change-cause="{{CAUSE}}" --overwrite
kubectl -n {{NS}} rollout status deployment/{{APP}}
kubectl -n {{NS}} rollout history deployment/{{APP}}

# 3. Roll back to the previous revision
kubectl -n {{NS}} rollout undo deployment/{{APP}}
kubectl -n {{NS}} rollout status deployment/{{APP}}

# 4. Save the history
kubectl -n {{NS}} rollout history deployment/{{APP}} > {{HISTORY_FILE}}
cat {{HISTORY_FILE}}
```

The history now looks like this (revision 1 became revision 3):

```
REVISION  CHANGE-CAUSE
2         {{CAUSE}}
3         <none>
```

**Why:** every change to the Pod template creates a new ReplicaSet, and its
`deployment.kubernetes.io/revision` annotation is the revision number. The Deployment's
`kubernetes.io/change-cause` annotation is copied onto the current ReplicaSet, which is where
`rollout history` reads the CHANGE-CAUSE column from (`--record` is deprecated). `rollout undo`
copies the previous ReplicaSet's template back into the Deployment; that ReplicaSet is reused
and gets the next revision number, so the old revision 1 is listed as revision 3.

Docs: https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#rolling-back-a-deployment
