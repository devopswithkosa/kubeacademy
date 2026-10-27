CRDs are cluster-scoped objects: `kubectl get crd`. cert-manager's all belong to the `cert-manager.io` group.
---
`kubectl explain` works for custom resources too, as long as the CRD has a schema.
---
`kubectl explain certificate.spec.{{FIELD}} > ~/{{DOC_FILE}}`
