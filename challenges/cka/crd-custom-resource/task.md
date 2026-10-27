# Task

A backup operator was installed in the cluster. It is configured through its own resource type,
defined by the CustomResourceDefinition `backups.ops.kubeacademy.io`.

1. In namespace **`{{NS}}`**, create a resource of that type named **`{{NAME}}`** with:
   - `spec.schedule`: **`{{SCHEDULE}}`**
   - `spec.retention`: **`{{RETENTION}}`**
2. Write the list of **all** resources of this type in **all namespaces** (as printed by
   `kubectl get`) to **`{{OUTFILE}}`**. The list must include `{{NAME}}`.

Docs: Tasks → Extend Kubernetes → Use Custom Resources
