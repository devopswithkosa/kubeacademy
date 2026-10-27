Container ports live in `spec.template.spec.containers[].ports`. Find the container name with `kubectl -n {{NS}} get deploy {{DEPLOY}} -o yaml`.
---
`kubectl expose` can't set a fixed `nodePort`. Generate the Service with `--dry-run=client -o yaml`, then add `nodePort: {{NODE_PORT}}` under `ports`.
---
`kubectl -n {{NS}} expose deploy {{DEPLOY}} --name {{SVC}} --type NodePort --port {{SVC_PORT}} --target-port 80 --dry-run=client -o yaml > svc.yaml`
