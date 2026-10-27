`kubectl -n {{NS}} get pods` shows the status. What does the STATUS column say?
---
`kubectl -n {{NS}} describe pod <pod>` — read the Events at the bottom, especially the image name.
---
Look closely at the image name and tag: `kubectl -n {{NS}} set image deployment/{{DEPLOY}} {{DEPLOY}}={{IMAGE}}`.
