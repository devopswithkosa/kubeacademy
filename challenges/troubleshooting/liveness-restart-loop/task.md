# Task

**Ticket #4502 — {{NS}} on-call:** "The `{{DEPLOY}}` Pods in the `{{NS}}` namespace keep
restarting every few seconds. The logs look perfectly normal and the restart count just
keeps going up."

1. Find out why the containers of the Deployment `{{DEPLOY}}` are being restarted.
2. Fix it. The containers **must keep a liveness probe**, and it must check port **80**.
   Don't change the image.
3. Both replicas must be Ready and must **stop restarting**.
