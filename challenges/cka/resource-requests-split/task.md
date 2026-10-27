# Task

The Deployment `{{DEPLOY}}` in namespace `{{NS}}` runs **{{REPLICAS}} replicas** on node `{{WORKER}}`.
Its container requests far less than the node has to offer.

Current resources of the `{{DEPLOY}}` container:

| | CPU | Memory |
|---|---|---|
| requests | 100m | 100Mi |
| limits | 300m | 500Mi |

1. Change the container's **requests** so that the {{REPLICAS}} replicas **equally share the node's
   available resources** — the resources of `{{WORKER}}` that other Pods haven't already requested
2. Requests can't be higher than the limits. **Do not change the limits**
3. All {{REPLICAS}} replicas must be **Running** when you are done; none may stay Pending

Docs: Concepts → Configuration → Resource Management for Pods and Containers
