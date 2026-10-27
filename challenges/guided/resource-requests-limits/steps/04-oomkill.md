# What a memory limit really does

A memory limit is enforced by the kernel: a container that tries to use more is killed with
exit code 137 and reason **OOMKilled**. (A CPU limit never kills — it only throttles.)

Create a Pod `hog` whose container tries to allocate a 100 MiB buffer under a `32Mi` limit:

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: hog
  namespace: qos-lab
spec:
  containers:
  - name: hog
    image: busybox:1.36
    command: ["dd", "if=/dev/zero", "of=/dev/null", "bs=104857600", "count=1"]
    resources:
      requests: {cpu: 50m, memory: 32Mi}
      limits:   {cpu: 50m, memory: 32Mi}
YAML
kubectl -n qos-lab get pod hog -w        # OOMKilled, then CrashLoopBackOff (Ctrl-C to stop)
kubectl -n qos-lab describe pod hog | grep -A3 'Last State'
```

When the Pod has been OOMKilled at least once, run `lab check`.

Takeaways:

- **requests** = scheduling guarantee; always set them
- **memory limit** = hard kill switch; set it to protect the node from leaks
- **CPU limit** = throttling; often better left off for latency-sensitive apps
- QoS: no resources → **BestEffort**; some → **Burstable**; limits == requests everywhere → **Guaranteed**

<!-- solution -->
Apply the `hog` Pod manifest shown above and wait ~10 seconds:

```bash
kubectl -n qos-lab get pod hog \
  -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}'
```
