`kubectl -n {{NS}} describe pod <pending pod>` — read the `FailedScheduling` event.
---
Compare the Pod's `resources.requests.memory` with what a node can offer:
`kubectl describe node {{WORKER}} | grep -A6 Allocatable`.
---
`kubectl -n {{NS}} set resources deploy {{APP}} -c app --requests=memory={{MEM_REQ}} --limits=memory=256Mi`
