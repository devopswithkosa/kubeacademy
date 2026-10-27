`kubectl get crd backups.ops.kubeacademy.io -o yaml` shows the group, version, kind and scope.
`kubectl api-resources | grep kubeacademy` is quicker.
---
`kubectl explain backup.spec` lists the fields and their types. `retention` is an integer, so don't
quote it.
---
`apiVersion: ops.kubeacademy.io/v1`, `kind: Backup`. Afterwards:
`kubectl get backups -A > {{OUTFILE}}`.
