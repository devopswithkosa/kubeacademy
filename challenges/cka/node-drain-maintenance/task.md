# Task

Node `{{WORKER}}` needs a kernel update. The Deployment `{{APP}}` in namespace `{{NS}}` currently
runs its Pods there; they use an `emptyDir` volume for scratch data.

1. Mark `{{WORKER}}` as **unschedulable** and **evict** all workload Pods from it. DaemonSet Pods
   stay, and losing the `emptyDir` data is acceptable.
2. All **{{REPLICAS}}** Pods of `{{APP}}` must be **Running and Ready on `{{CONTROLPLANE}}`**.
3. Leave `{{WORKER}}` **cordoned** (the maintenance hasn't happened yet).

Don't change the Deployment.

Docs: Tasks → Administer a Cluster → Safely Drain a Node
