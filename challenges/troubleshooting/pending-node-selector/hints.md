`kubectl -n {{NS}} describe pod <pod>` — the scheduler explains in the Events why no node fits.
---
Compare the Deployment's `nodeSelector` with `kubectl get nodes --show-labels`.
---
You can't change the Deployment, but you can change the node: `kubectl label node {{WORKER}} {{LABEL_KEY}}={{LABEL_VALUE}}`.
