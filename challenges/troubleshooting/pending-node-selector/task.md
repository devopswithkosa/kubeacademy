# Task

**Ticket #4210 — {{NS}} team:** "We rolled out `{{DEPLOY}}` in the `{{NS}}`
namespace an hour ago and its Pods have been **Pending** ever since. The GPU node is
`{{WORKER}}`."

1. Find out why the Pods of the Deployment `{{DEPLOY}}` are not scheduled.
2. Make both replicas run on node `{{WORKER}}`.
3. **Do not modify the `{{DEPLOY}}` Deployment** — the {{NS}} team owns its spec.
