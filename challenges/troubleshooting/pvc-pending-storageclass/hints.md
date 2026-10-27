The Pod is Pending because of its volume. `kubectl -n {{NS}} describe pvc {{PVC}}` — what does it wait for?
---
Compare the claim's `storageClassName` with `kubectl get storageclass`. Which one is marked `(default)`?
---
`storageClassName` can't be edited. Scale the Deployment to 0, delete and recreate the PVC with the default class (or no class at all), then scale back to 1.
