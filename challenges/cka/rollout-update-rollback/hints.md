`kubectl set image deployment/<name> <container>=<image>` changes the image. Find the container name with `kubectl get deploy -o yaml`.
---
`kubectl annotate deployment/<name> kubernetes.io/change-cause="..."` sets the text shown in the CHANGE-CAUSE column of `kubectl rollout history`.
---
`kubectl rollout undo deployment/<name>` goes back one revision; `kubectl rollout status` waits for it. Then redirect `kubectl rollout history ...` into the file.
