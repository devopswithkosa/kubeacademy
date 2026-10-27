`kubectl get pv {{PV}} -o yaml` — the claim has to match its access mode, size **and** `storageClassName`.
---
`spec.volumeName: {{PV}}` in the PVC binds it to that exact PV instead of letting a provisioner create a new one.
---
After the PVC exists, set `claimName: {{DB}}` in `~/mariadb-deploy.yaml` and `kubectl apply -f ~/mariadb-deploy.yaml`. A `Pending` PVC on a `WaitForFirstConsumer` class binds once the Pod is scheduled.
