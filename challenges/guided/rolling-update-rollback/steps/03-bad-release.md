# Ship a bad release (on purpose)

Now roll out an image tag that doesn't exist — a typo that could happen to anyone:

```bash
kubectl -n rollout-lab set image deployment/web web=nginx:1.27-alpine-typo
kubectl -n rollout-lab annotate deployment/web kubernetes.io/change-cause="typo release" --overwrite
kubectl -n rollout-lab rollout status deployment/web --timeout=20s   # never completes
kubectl -n rollout-lab get pods
```

One new Pod sits in `ErrImagePull` / `ImagePullBackOff`, and **all 4 old Pods keep serving**:
`maxUnavailable: 0` means the controller won't remove an old Pod until a new one is Ready.
The same protection applies when the image is fine but the readiness probe fails.

Tip: set `progressDeadlineSeconds` (default 600) so a stuck rollout is reported as
`Progressing=False` quickly — CI pipelines can then fail fast.

When you see the failing Pod and 4 available replicas, run `lab check`.

<!-- solution -->
```bash
kubectl -n rollout-lab set image deployment/web web=nginx:1.27-alpine-typo
```
