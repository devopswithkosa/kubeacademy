# Task

**Ticket #4960 — platform on-call:** "Node `{{WORKER}}` shows **NotReady** since this
morning's maintenance window. Nothing new gets scheduled there. The maintenance notes only
say *'tidied up kubelet configuration'*."

1. Find out why `{{WORKER}}` is NotReady.
2. Fix it so that `{{WORKER}}` is **Ready** again.
3. The kubelet on `{{WORKER}}` must be running **and** enabled, so it also comes back after
   a reboot.

> You can reach the node with `ssh {{WORKER}}`.
