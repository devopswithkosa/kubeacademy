# Cordon the node

See where the Pods run, then cordon the worker:

```bash
kubectl -n drain-lab get pods -o wide            # mostly on {{WORKER}}
kubectl cordon {{WORKER}}
kubectl get nodes                                # STATUS: Ready,SchedulingDisabled
kubectl -n drain-lab get pods -o wide            # nothing moved!
```

Cordoning only sets `spec.unschedulable: true` (plus a `NoSchedule` taint). Running Pods are
**not** touched; only *new* Pods avoid the node. Try it: scale `web` to 5 and the new Pod lands
elsewhere — then scale back to 4.

```bash
kubectl -n drain-lab scale deployment web --replicas=5
kubectl -n drain-lab get pods -o wide
kubectl -n drain-lab scale deployment web --replicas=4
```

Then run `lab check`.

<!-- solution -->
```bash
kubectl cordon {{WORKER}}
```
