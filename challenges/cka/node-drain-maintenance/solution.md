# Solution

```bash
kubectl -n {{NS}} get pods -o wide                 # all on {{WORKER}}

kubectl drain {{WORKER}} --ignore-daemonsets --delete-emptydir-data

kubectl get nodes                                  # {{WORKER}}  Ready,SchedulingDisabled
kubectl -n {{NS}} get pods -o wide                 # all on {{CONTROLPLANE}}, Running
kubectl -n {{NS}} rollout status deploy {{APP}}
```

**Why:** `kubectl drain` first **cordons** the node (`spec.unschedulable: true`), then **evicts**
its Pods through the Eviction API, which respects PodDisruptionBudgets. The Deployment's
ReplicaSet replaces each evicted Pod, and since `{{WORKER}}` is cordoned the scheduler places the
replacements on `{{CONTROLPLANE}}`. The Deployment only *prefers* `{{WORKER}}`, which is why its
Pods may run elsewhere. DaemonSet Pods are ignored because their controller would put them straight
back, and `--delete-emptydir-data` confirms you accept losing `emptyDir` contents.
`kubectl uncordon` ends the maintenance later.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/
