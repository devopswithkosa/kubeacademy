# Pin by digest

Find out *exactly* which image the `web` Pods are running — the kubelet records the resolved
digest in the Pod status:

```bash
kubectl -n images-lab get pods -l app=web \
  -o jsonpath='{.items[0].status.containerStatuses[0].imageID}{"\n"}'
# docker.io/library/nginx@sha256:0123...
```

Pin the Deployment to that digest. Both forms work; the second keeps the human-readable tag
for documentation, but only the digest is used for pulling:

```bash
DIGEST=$(kubectl -n images-lab get pods -l app=web \
  -o jsonpath='{.items[0].status.containerStatuses[0].imageID}' | sed 's/.*@//')
kubectl -n images-lab set image deployment/web web=nginx:1.27-alpine@$DIGEST
kubectl -n images-lab rollout status deployment/web
kubectl -n images-lab get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

Now every node runs byte-for-byte the same image, and a rollback restores exactly what ran
before. Tools like Renovate or Dependabot can bump digests for you through pull requests.

Takeaways:

- never deploy `:latest` (or untagged images)
- pin a specific tag at least; pin a **digest** for full reproducibility
- `IfNotPresent` is the right policy for pinned images

<!-- solution -->
```bash
DIGEST=$(kubectl -n images-lab get pods -l app=web \
  -o jsonpath='{.items[0].status.containerStatuses[0].imageID}' | sed 's/.*@//')
kubectl -n images-lab set image deployment/web web=nginx:1.27-alpine@$DIGEST
```
