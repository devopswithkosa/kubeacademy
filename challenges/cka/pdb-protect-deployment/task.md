# Task

Node maintenance (`kubectl drain`) must never take down too many Pods of the Deployment
`{{APP}}` in namespace `{{NS}}` ({{REPLICAS}} replicas).

1. Create a PodDisruptionBudget named **`{{PDB}}`** in `{{NS}}`
2. It must select **only** the Pods of Deployment `{{APP}}` (look at their labels — other
   workloads in the namespace share some of them)
3. It must use **`{{PDB_FIELD}}: {{PDB_VALUE}}`** (and not the other field)

Do not change the Deployments.

Docs: Tasks → Run Applications → Specifying a Disruption Budget for your Application
