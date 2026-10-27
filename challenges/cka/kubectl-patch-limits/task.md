# Task

The Deployment `{{DEPLOY}}` in namespace `{{NS}}` keeps hitting its resource limits.
Its container `nginx` currently has:

| | CPU | Memory |
|---|---|---|
| requests | 100m | 128Mi |
| limits | 200m | 256Mi |

Using **`kubectl patch`**:

1. Raise the **CPU limit** of container `nginx` to **{{CPU_LIMIT}}**
2. Raise the **memory limit** of container `nginx` to **{{MEM_LIMIT}}**

Do **not** change the requests. The Deployment must stay at **2 available replicas**, and the
running Pods must have the new limits.

Docs: Tasks → Manage Kubernetes Objects → Update API Objects in Place Using kubectl patch
