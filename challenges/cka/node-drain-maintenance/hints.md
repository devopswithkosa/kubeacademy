One `kubectl` command both cordons a node and evicts its Pods.
---
`kubectl drain` refuses to continue when it finds DaemonSet Pods or Pods with `emptyDir` volumes.
Its error message names the flags that allow it.
---
`kubectl drain {{WORKER}} --ignore-daemonsets --delete-emptydir-data`, then
`kubectl -n {{NS}} get pods -o wide`. Don't run `uncordon`.
