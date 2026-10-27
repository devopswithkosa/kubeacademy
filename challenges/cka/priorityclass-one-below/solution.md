# Solution

Find the highest user-defined value (the `system-*` classes are built in):

```bash
kubectl get priorityclass --sort-by=.value
# {{TOP_PC}}  {{TOP}}  is the highest user-defined class -> use {{TARGET}}
```

```bash
kubectl create priorityclass {{PC}} --value={{TARGET}} \
  --description="report-generator, just below {{TOP_PC}}"

kubectl -n {{NS}} patch deploy report-generator \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"{{PC}}"}}}}'

kubectl -n {{NS}} rollout status deploy report-generator
kubectl -n {{NS}} get pods -o custom-columns=NAME:.metadata.name,PRIO:.spec.priority
```

**Why:** the priority admission plugin resolves `priorityClassName` to an integer and writes it
to `spec.priority` when the Pod is created — that's why the Deployment has to roll out new Pods
before they carry the new value. `globalDefault` defaults to `false`; only one class in the
cluster may set it to `true`, and it would apply to every Pod without a class.

Docs: https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/
