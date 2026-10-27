# Tune scale-down and stop the load

By default an HPA waits **5 minutes** (`stabilizationWindowSeconds: 300`) before scaling down, so
a short dip in traffic doesn't throw away capacity you'll need again. That is usually what you
want in production — but you can tune it with `spec.behavior`.

1. Set the scale-down stabilization window to **60** seconds.
2. Delete the load generator(s).

```bash
kubectl -n hpa-lab patch hpa web --type=merge \
  -p '{"spec":{"behavior":{"scaleDown":{"stabilizationWindowSeconds":60}}}}'
kubectl -n hpa-lab delete pod load --now      # and load2 if you created it
kubectl -n hpa-lab get hpa web -w             # back to 1 replica after ~1-2 minutes
```

Takeaways:

- no **request** → no utilization → no autoscaling (`<unknown>`)
- utilization is relative to the request, so a wrong request means wrong scaling
- `behavior` controls how fast the HPA scales up and down

Run `lab check` once the load is gone (you don't need to wait for the scale-down).

<!-- solution -->
```bash
kubectl -n hpa-lab patch hpa web --type=merge \
  -p '{"spec":{"behavior":{"scaleDown":{"stabilizationWindowSeconds":60}}}}'
kubectl -n hpa-lab delete pod load --now
```

Or in the HPA spec:

```yaml
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 60
```
