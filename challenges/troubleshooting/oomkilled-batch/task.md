# Task

**Ticket #4617 — data platform:** "The `{{DEPLOY}}` Pods in the `{{NS}}` namespace restart
over and over. `kubectl get pods` sometimes shows **OOMKilled**. Each batch needs to hold
roughly {{BATCH_MB}} MiB in memory — that's by design and won't change."

1. Find out why the containers of the Deployment `{{DEPLOY}}` are killed.
2. Fix it by giving the container a memory **limit of at least `{{MIN_LIMIT}}`**.
   Do **not** change the container's command or image.
3. The Pods must run without being OOMKilled again.
