# Solution

```bash
kubectl taint nodes {{WORKER}} {{TAINT_KEY}}={{TAINT_VALUE}}:NoSchedule
kubectl describe node {{WORKER}} | grep -A2 Taints

kubectl -n {{NS}} run {{POD}} --image=nginx:1.27-alpine \
  --dry-run=client -o yaml > {{POD}}.yaml
```

Add the toleration (and pin it to the node) in `{{POD}}.yaml`:

```yaml
spec:
  nodeSelector:
    kubernetes.io/hostname: {{WORKER}}
  tolerations:
  - key: {{TAINT_KEY}}
    operator: Equal
    value: {{TAINT_VALUE}}
    effect: NoSchedule
  containers:
  - name: {{POD}}
    image: nginx:1.27-alpine
```

```bash
kubectl apply -f {{POD}}.yaml
kubectl -n {{NS}} get pod {{POD}} -o wide
```

**Why:** a `NoSchedule` taint makes the scheduler skip the node for every Pod that doesn't
tolerate it (Pods already running there stay). A toleration lifts that restriction for one
Pod but does not *attract* it — that's the job of a nodeSelector or node affinity.

Docs: https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/
