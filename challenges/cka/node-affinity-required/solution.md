# Solution

```bash
kubectl label node {{WORKER}} {{LABEL_KEY}}={{LABEL_VAL}}
kubectl get nodes -L {{LABEL_KEY}}

kubectl -n {{NS}} edit deployment {{APP}}
```

Add the affinity to the **Pod template** (`spec.template.spec`):

```yaml
spec:
  template:
    spec:
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
            - matchExpressions:
              - key: {{LABEL_KEY}}
                operator: In
                values:
                - {{LABEL_VAL}}
      containers:
      ...
```

```bash
kubectl -n {{NS}} rollout status deployment {{APP}}
kubectl -n {{NS}} get pods -l app={{APP}} -o wide      # NODE = {{WORKER}}
```

**Why:** `requiredDuringScheduling...` is a hard rule: the scheduler only considers nodes whose
labels match one of the `nodeSelectorTerms`. Changing the Pod template triggers a rolling
update, so the new Pods are scheduled with the rule and the old ones (which may have run on
the other node) are removed. `IgnoredDuringExecution` means that removing the label later does
not evict running Pods. Unlike `nodeSelector`, affinity supports operators such as `In`,
`NotIn` and `Exists`.

Docs: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#node-affinity
