`kubectl expose deployment` creates a Service from a Deployment's selector. It accepts `--type`, `--port` and `--target-port`.
---
`kubectl create ingress <name> --rule="host/path*=service:port"` creates an Ingress. The trailing `*` makes the path type `Prefix`.
---
Find the assigned node port with `kubectl -n {{NS}} get svc {{SVC}}`, and a node IP with `kubectl get nodes -o wide`.
