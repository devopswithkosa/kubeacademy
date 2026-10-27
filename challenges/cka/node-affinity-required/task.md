# Task

The Deployment `{{APP}}` in namespace `{{NS}}` ({{REPLICAS}} replicas) needs fast local disks,
which only node `{{WORKER}}` has.

1. Label node **`{{WORKER}}`** with **`{{LABEL_KEY}}={{LABEL_VAL}}`** (no other node may carry this label).
2. Change Deployment `{{APP}}` so that its Pods can **only** be scheduled on nodes with that
   label, using **`requiredDuringSchedulingIgnoredDuringExecution` node affinity**.
   Do **not** use `nodeSelector` or `nodeName`.
3. All {{REPLICAS}} Pods of `{{APP}}` must be Running and Ready on `{{WORKER}}`.

Keep the replica count at {{REPLICAS}}.

Docs: Concepts → Scheduling, Preemption and Eviction → Assigning Pods to Nodes → Node affinity
