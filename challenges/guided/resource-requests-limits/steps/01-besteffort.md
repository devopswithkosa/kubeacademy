# BestEffort: no requests, no limits

Look at the QoS class Kubernetes gave the existing `web` Pods:

```bash
kubectl -n qos-lab get pods -l app=web \
  -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
```

They are **BestEffort**: no container sets any request or limit. The scheduler reserves nothing
for them, and they are the first to be evicted when the node runs short of memory.

Create one more BestEffort Pod yourself, called `be`:

```bash
kubectl -n qos-lab run be --image=nginx:1.27-alpine
kubectl -n qos-lab get pod be -o jsonpath='{.status.qosClass}{"\n"}'
```

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n qos-lab run be --image=nginx:1.27-alpine
```
