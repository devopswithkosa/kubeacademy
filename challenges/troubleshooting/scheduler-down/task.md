# Task

**Ticket #6112 — {{NS}} team:** "We deployed `{{APP}}` ({{REPLICAS}} replicas) to namespace
`{{NS}}` and its Pods have been **Pending** ever since. `kubectl describe pod` shows no
events at all. Other teams report that *new* Pods are stuck too, while old ones keep running.
Platform did some 'control plane hardening' on `{{CONTROLPLANE}}` right before."

1. Find out why new Pods are not placed on any node.
2. Repair the broken control plane component on `{{CONTROLPLANE}}` so its Pod is
   **Running and healthy** again.
3. All {{REPLICAS}} Pods of `{{APP}}` must be scheduled and Ready.
4. Do **not** modify the `{{APP}}` Deployment (no `nodeName`, no other scheduler).
