# Task

**Ticket #4388 — {{NS}} team:** "Calls to `http://{{APP}}.{{NS}}` fail with
connection refused or time out. The `{{APP}}` Pods themselves look healthy."

1. Find out why the Service `{{APP}}` in the `{{NS}}` namespace doesn't deliver
   traffic to the `{{APP}}` Pods.
2. Fix it by changing the **Service** only — do not modify the `{{APP}}` Deployment.
3. `http://{{APP}}.{{NS}}:80` must return HTTP 200 from inside the cluster.
