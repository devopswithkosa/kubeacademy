# Solution

1. Add the named port (strategic merge patch matches the container by name):

```bash
kubectl -n {{NS}} get deploy {{DEPLOY}} -o jsonpath='{.spec.template.spec.containers[*].name}'
kubectl -n {{NS}} patch deploy {{DEPLOY}} -p '
{"spec":{"template":{"spec":{"containers":[{"name":"nginx",
  "ports":[{"name":"{{PORT_NAME}}","containerPort":80,"protocol":"TCP"}]}]}}}}'
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
```

2. Create the Service with a fixed node port:

```bash
kubectl -n {{NS}} expose deploy {{DEPLOY}} --name {{SVC}} \
  --type NodePort --port {{SVC_PORT}} --target-port 80 --protocol TCP \
  --dry-run=client -o yaml > svc.yaml
# add under the port entry:   nodePort: {{NODE_PORT}}
kubectl apply -f svc.yaml
kubectl -n {{NS}} get svc,endpointslices
curl -s -o /dev/null -w '%{http_code}\n' http://$(kubectl get node {{WORKER}} -o jsonpath='{.status.addresses[0].address}'):{{NODE_PORT}}
```

**Why:** naming a container port documents it and lets Services target it by name
(`targetPort: {{PORT_NAME}}`), so the Pod can change its port number without touching the Service.
A NodePort Service opens the same port on every node; set `nodePort` explicitly when clients
expect a fixed port (it must be inside 30000-32767 and free).

Docs: https://kubernetes.io/docs/concepts/services-networking/service/#nodeport-custom-port
