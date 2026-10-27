# Guaranteed: limits equal requests

Now add **limits equal to the requests** for both CPU and memory:

```bash
kubectl -n qos-lab set resources deployment web \
  --requests=cpu=100m,memory=64Mi --limits=cpu=100m,memory=64Mi
kubectl -n qos-lab rollout status deployment web
kubectl -n qos-lab get pods -l app=web \
  -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
```

When *every* container has `limits == requests` for both CPU and memory, the Pod is
**Guaranteed**: it is the last to be evicted under memory pressure and its behaviour is the
most predictable. Use it for critical workloads such as databases.

A common, pragmatic alternative for stateless apps: set the memory limit equal to the memory
request (memory can't be reclaimed without killing), but leave CPU unlimited so the app can
burst into idle CPU instead of being throttled.

<!-- solution -->
```bash
kubectl -n qos-lab set resources deployment web \
  --requests=cpu=100m,memory=64Mi --limits=cpu=100m,memory=64Mi
```
