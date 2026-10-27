# Hit the maximum

First try a Pod that asks for more than the max:

```bash
kubectl -n limits-lab apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: greedy
spec:
  containers:
  - name: greedy
    image: nginx:1.27-alpine
    resources:
      limits:
        cpu: "1"
        memory: 512Mi
YAML
```

It's refused: *"maximum cpu usage per Container is 500m, but limit is 1"*.

Now create **`greedy`** again with limits **exactly at the max** (`cpu: 500m`, `memory: 256Mi`)
and **no requests**. Then look at its requests:

```bash
kubectl -n limits-lab get pod greedy -o jsonpath='{.spec.containers[0].resources}{"\n"}'
```

The requests are `500m/256Mi`, not the `defaultRequest`. When a container sets a limit but no
request, Kubernetes copies the limit into the request *before* the LimitRange defaults apply.
Set requests explicitly if you want them lower.

<!-- solution -->
```bash
kubectl -n limits-lab apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: greedy
spec:
  containers:
  - name: greedy
    image: nginx:1.27-alpine
    resources:
      limits:
        cpu: 500m
        memory: 256Mi
YAML
```
