# Solution

1. Diagnose:

```bash
kubectl -n {{NS}} get pods                                   # Pending
kubectl -n {{NS}} describe pod <pod> | tail -3
# 0/2 nodes are available: 2 Insufficient memory. preemption: ...
kubectl -n {{NS}} get deploy {{APP}} -o jsonpath='{.spec.template.spec.containers[0].resources}'
# requests.memory {{BIG_REQ}} — more than any node's allocatable memory (~2Gi here)
kubectl describe node {{WORKER}} | grep -A6 Allocatable
```

2. Fix the request (and keep a limit that is at least as large):

```bash
kubectl -n {{NS}} set resources deployment {{APP}} -c app \
  --requests=memory={{MEM_REQ}} --limits=memory=256Mi
kubectl -n {{NS}} rollout status deployment {{APP}}
kubectl -n {{NS}} get pods -o wide
```

(`kubectl edit deploy {{APP}}` works just as well.)

**Why:** the scheduler places a Pod only on a node whose *allocatable* memory minus the
requests of the Pods already there is at least the Pod's **request**. A request bigger than any
node can never fit, so the Pod stays Pending with `Insufficient memory`. Limits don't affect
scheduling (they cap usage at runtime), but a limit lower than the request is rejected, so the
limit has to be ≥ the request.

Docs: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/#how-pods-with-resource-requests-are-scheduled
