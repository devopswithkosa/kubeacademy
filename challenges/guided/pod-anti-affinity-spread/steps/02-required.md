# Required anti-affinity: a hard rule

Create a second Deployment, `cache`, with 3 replicas and a **required** anti-affinity rule —
"never two cache Pods on the same node":

```bash
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache
  namespace: affinity-lab
spec:
  replicas: 3
  selector:
    matchLabels: {app: cache}
  template:
    metadata:
      labels: {app: cache}
    spec:
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
          - topologyKey: kubernetes.io/hostname
            labelSelector:
              matchLabels:
                app: cache
      containers:
      - name: cache
        image: nginx:1.27-alpine
YAML
kubectl -n affinity-lab get pods -l app=cache -o wide
kubectl -n affinity-lab describe pod -l app=cache | grep -A2 FailedScheduling
```

Two Pods run, one on each node; the third stays **Pending** with *didn't match pod
anti-affinity rules*. With 2 nodes there is simply nowhere legal to put it. Required rules are
right when co-location is genuinely dangerous (e.g. replicas of a quorum-based store), but
they cap your replica count at the number of nodes.

When you see one Pending `cache` Pod, run `lab check`.

<!-- solution -->
Apply the `cache` manifest shown above as-is.
