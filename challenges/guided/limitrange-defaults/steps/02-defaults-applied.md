# See the defaults injected

Create a Pod **`plain`** without any resources:

```bash
kubectl -n limits-lab run plain --image=nginx:1.27-alpine
kubectl -n limits-lab get pod plain -o jsonpath='{.spec.containers[0].resources}{"\n"}'
kubectl -n limits-lab get pod legacy -o jsonpath='{.spec.containers[0].resources}{"\n"}'
```

`plain` got `requests: 100m/64Mi` and `limits: 200m/128Mi` written into its spec by the
admission controller. `legacy`, created before the LimitRange, still has nothing — existing Pods
are never mutated, they only pick up the defaults when they are re-created.

<!-- solution -->
```bash
kubectl -n limits-lab run plain --image=nginx:1.27-alpine
```
