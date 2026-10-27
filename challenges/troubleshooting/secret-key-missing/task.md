# Task

**Ticket #5502 — {{NS}} team:** "After this morning's credential rotation the Pods of
`{{APP}}` (namespace `{{NS}}`) never start. `kubectl get pods` shows
**CreateContainerConfigError**. The security team says the new value is ready:
`{{SVALUE}}`."

1. Find out why the containers can't be created.
2. Fix it **in the Secret `{{SECRET}}`**: the value the application expects must be
   **`{{SVALUE}}`**. Keep the Secret's existing keys.
3. Do **not** modify the `{{APP}}` Deployment.
4. Both replicas must be Running and Ready, and the application must see the new value.
