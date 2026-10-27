`kubectl patch` defaults to a *strategic merge* patch for Deployments: containers are matched by `name`, and fields you leave out are kept.
---
The patch only needs the path down to the limits: `spec.template.spec.containers[{name: nginx}].resources.limits`.
---
`kubectl -n {{NS}} patch deploy {{DEPLOY}} -p '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","resources":{"limits":{"cpu":"{{CPU_LIMIT}}","memory":"{{MEM_LIMIT}}"}}}]}}}}'`
