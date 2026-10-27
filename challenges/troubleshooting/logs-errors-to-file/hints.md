The Pod has more than one container. `kubectl -n {{NS}} get pod {{POD}} -o jsonpath='{.spec.containers[*].name}'`
---
`kubectl logs` takes `-c <container>`; without it you get the default (first) container.
---
`kubectl -n {{NS}} logs {{POD}} -c {{CONTAINER}} | grep {{MARKER}} > {{FILE}}` — no `-i`,
lower-case "error" lines don't count.
