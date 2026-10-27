# Task

A CI pipeline needs to create workloads, but only in its own namespace `{{NS}}`.

1. Create a ClusterRole named **`{{ROLE}}`** that allows **only** the `create` verb on the
   resource types **Deployment**, **StatefulSet** and **DaemonSet**.
2. Create a ServiceAccount named **`{{SA}}`** in the existing namespace **`{{NS}}`**.
3. Bind the ClusterRole `{{ROLE}}` to the ServiceAccount `{{SA}}`, **limited to the namespace
   `{{NS}}`**. Name the binding **`{{BINDING}}`**.

The ServiceAccount must not get any permissions outside `{{NS}}`.

Docs: Reference → API Access Control → Using RBAC Authorization
