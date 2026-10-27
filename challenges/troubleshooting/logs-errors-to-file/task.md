# Task

**Ticket #2875 — incident review:** "Last night `{{POD}}` (namespace `{{NS}}`) had a bad
hour. For the post-mortem we need every **`{{MARKER}}`** line the application wrote."

1. Take the logs of container **`{{CONTAINER}}`** of Pod **`{{POD}}`** in namespace `{{NS}}`.
2. Save **only the lines that contain the string `{{MARKER}}`** (case-sensitive, complete
   lines, in their original order) to **`{{FILE}}`**.
3. Don't restart or change the Pod.
