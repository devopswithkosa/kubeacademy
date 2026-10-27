# Task

**Ticket #6187 — {{NS}} team:** "We applied the Deployment `{{APP}}` ({{REPLICAS}} replicas)
in namespace `{{NS}}`. `kubectl get deploy` shows it with **0/{{REPLICAS}}** and it never gets
a ReplicaSet or any Pods. Scaling existing Deployments doesn't do anything either. The change
log mentions *'tidied up control plane flags'* on `{{CONTROLPLANE}}`."

1. Find out why the Deployment never creates a ReplicaSet or Pods.
2. Repair the broken control plane component on `{{CONTROLPLANE}}` so its Pod is
   **Running and healthy** again.
3. `{{APP}}` must end up with **{{REPLICAS}} available replicas**.
4. Do not change the `{{APP}}` Deployment and don't create its Pods by hand.
