# Generate load and watch it scale

Start a load generator Pod that hammers the Service in a loop:

```bash
kubectl -n hpa-lab run load --image=busybox:1.36 --restart=Never -- \
  /bin/sh -c "while true; do wget -q -O- http://web >/dev/null; done"
```

In another terminal (or with `-w`), watch the HPA react:

```bash
kubectl -n hpa-lab get hpa web -w
kubectl -n hpa-lab top pods
```

Within a minute or two utilization climbs well above 50% and REPLICAS grows. The HPA computes
`desired = ceil(current × currentUtilization / target)` and caps it at `maxReplicas`. If the
percentage stays under 50% after a minute, start a second generator named `load2`.

When the HPA has scaled `web` beyond 1 replica, run `lab check` (it waits up to 2 minutes).

<!-- solution -->
```bash
kubectl -n hpa-lab run load --image=busybox:1.36 --restart=Never -- \
  /bin/sh -c "while true; do wget -q -O- http://web >/dev/null; done"
kubectl -n hpa-lab get hpa web -w
```
