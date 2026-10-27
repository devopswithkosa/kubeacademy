`kubectl describe node {{WORKER}}` shows **Allocatable** and, under **Allocated resources**, what other Pods already request.
---
Divide what's left by 3 and round down with some headroom. Init containers don't run alongside the app container, so they don't add to the Pod's request when they match it.
---
`kubectl -n {{NS}} set resources deploy {{DEPLOY}} --requests=cpu=<x>,memory=<y> --limits=cpu=<x>,memory=<y>` updates every container, init containers included — check the YAML afterwards.
