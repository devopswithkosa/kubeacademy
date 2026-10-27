# Solution

1. Stop the Pods and look at what the node can give:

```bash
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas=0
kubectl get node {{WORKER}} -o jsonpath='{.status.allocatable}{"\n"}'
kubectl describe node {{WORKER}} | grep -A8 'Allocated resources'
```

Example: allocatable `cpu: 1` (1000m) and `memory: 1846540Ki` (≈1800Mi), with ~100m CPU
already requested by DaemonSets such as Cilium.

2. Work out a per-Pod share and keep headroom:

```
CPU:    (1000m - 100m already requested) / 3 ≈ 300m  -> use 250m
Memory: 1800Mi / 3 = 600Mi                        -> use 450Mi
```

3. Set **identical** resources on both containers (requests = limits here, which also gives the
Pods the `Guaranteed` QoS class):

```bash
# no -c: every container, init containers included, is updated
kubectl -n {{NS}} set resources deploy {{DEPLOY}} \
  --requests=cpu=250m,memory=450Mi --limits=cpu=250m,memory=450Mi

kubectl -n {{NS}} get deploy {{DEPLOY}} -o yaml | grep -B2 -A6 'resources:'
```

If your kubectl doesn't touch the init container, add the same `resources:` block to it with
`kubectl -n {{NS}} edit deploy {{DEPLOY}}`.

4. Scale back up:

```bash
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas=3
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
kubectl -n {{NS}} get pods -o wide
```

Use your node's real numbers — anything that leaves room for system Pods and still lets all 3
replicas schedule is correct.

**Why:** the scheduler places a Pod using its *effective* request: the larger of the biggest init
container request and the sum of the app containers' requests. Init containers run one at a time
before the app starts, so giving them the same values as `web` doesn't double the Pod's
footprint. Allocatable is already capacity minus kube/system reservations, but DaemonSet Pods
still take part of it, so dividing it exactly by 3 would leave the third Pod `Pending`.

Docs: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
