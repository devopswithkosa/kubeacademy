# Task

The `{{DEPLOY}}` Deployment in the `{{NS}}` namespace runs **3** replicas, all pinned to node
`{{WORKER}}`. Its containers have no resource requests or limits, which makes the node unstable
under load. Each Pod has an init container `fetch-assets` and a main container `web`.

1. Scale the `{{DEPLOY}}` Deployment down to **0** replicas.
2. Edit the Deployment so that `{{WORKER}}`'s **allocatable** CPU and memory are divided evenly
   across the **3** Pods, leaving sufficient overhead for system components and the other Pods
   already on the node.
3. Every Pod gets the same CPU and memory **requests** and **limits**.
4. The init container and the main container must use **exactly the same** requests and limits.
5. Scale the Deployment back to **3** replicas. All 3 Pods must be Running.

Docs: Concepts → Configuration → Resource Management for Pods and Containers
