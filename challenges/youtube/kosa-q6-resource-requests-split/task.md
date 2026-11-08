# Task

A WordPress Deployment `{{DEPLOY}}` in namespace `{{NS}}` runs **{{REPLICAS}} replicas** on node `{{WORKER}}`.

Current resources of the `{{DEPLOY}}` container:

| | CPU | Memory |
|---|---|---|
| requests | 100m | 100Mi |
| limits | 300m | 500Mi |

1. Edit the Deployment so that each Pod's **requests** **equally divide the node's available
   resources** among the {{REPLICAS}} replicas, leaving room for what other Pods on `{{WORKER}}` already request
2. **Do not change the limits.** Requests can't be higher than the limits
3. All {{REPLICAS}} replicas must be **Running** when you are done; none may stay Pending

Docs: Concepts → Configuration → Resource Management for Pods and Containers
