# Events: what Kubernetes tried to do

The `frontend` Pod never starts. Its own logs are empty — the container never ran — so ask
Kubernetes instead:

```bash
kubectl -n obs-lab get events --sort-by=.metadata.creationTimestamp | tail -20
kubectl -n obs-lab get events --field-selector type=Warning
kubectl -n obs-lab events --types=Warning                  # newer command, already sorted
kubectl -n obs-lab describe pod -l app=frontend           # the Events section at the bottom
```

You'll find `Failed to pull image "nginx:1.27-alpne" ... not found` and `ImagePullBackOff`.
Fix the Deployment so it uses **`nginx:1.27-alpine`**.

Events are kept for only **1 hour** by default and are not a log of record — look at them early,
and ship them elsewhere if you need history. Without `--sort-by`, `get events` output is not in
time order.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n obs-lab set image deployment/frontend frontend=nginx:1.27-alpine
```
