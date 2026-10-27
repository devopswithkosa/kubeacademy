# Solution

```bash
kubectl -n {{NS}} get pods
# {{DEPLOY}}-...   0/1   ImagePullBackOff
kubectl -n {{NS}} describe pod -l app={{DEPLOY}} | grep -A10 Events
# Failed to pull image "{{BAD_IMAGE}}": ... not found
```

The image reference has a typo (`{{BAD_IMAGE}}` instead of `{{IMAGE}}`). Point the container
at the right image:

```bash
kubectl -n {{NS}} set image deployment/{{DEPLOY}} {{DEPLOY}}={{IMAGE}}
kubectl -n {{NS}} rollout status deployment/{{DEPLOY}}
```

(`kubectl -n {{NS}} edit deploy {{DEPLOY}}` works just as well.)

**Why:** the kubelet asks the container runtime to pull the exact `image:tag` in the Pod
spec. A repository or tag that doesn't exist in the registry fails with `ErrImagePull`, and
the kubelet then retries with an increasing back-off (`ImagePullBackOff`). The Pod events
always show the registry's answer — check `describe` before anything else.

Docs: https://kubernetes.io/docs/concepts/containers/images/#imagepullbackoff
