`kubectl get priorityclass` — the `system-*` classes don't count as user-defined.
---
`kubectl create priorityclass --help` — the value flag is `--value`. Don't pass `--global-default`.
---
`kubectl -n {{NS}} patch deploy report-generator -p '{"spec":{"template":{"spec":{"priorityClassName":"{{PC}}"}}}}'`
