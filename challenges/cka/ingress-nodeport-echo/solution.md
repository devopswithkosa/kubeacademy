# Solution

```bash
kubectl -n {{NS}} expose deployment echo --name {{SVC}} \
  --type NodePort --port {{SVC_PORT}} --target-port 8080

kubectl -n {{NS}} create ingress echo \
  --rule="{{ING_HOST}}{{ING_PATH}}*={{SVC}}:{{SVC_PORT}}" --dry-run=client -o yaml > echo-ing.yaml
kubectl apply -f echo-ing.yaml
kubectl -n {{NS}} get ingress echo -o yaml | grep -A8 rules
```

Test the NodePort:

```bash
NODE_PORT=$(kubectl -n {{NS}} get svc {{SVC}} -o jsonpath='{.spec.ports[0].nodePort}')
NODE_IP=$(kubectl get node {{WORKER}} -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
curl http://$NODE_IP:$NODE_PORT{{ING_PATH}}
```

**Why:** a NodePort Service opens the same port (30000-32767) on every node and forwards it
to the Service's Pods. The Service `port` ({{SVC_PORT}}) is what clients inside the cluster and the
Ingress use; `targetPort` (8080) is where the container listens. An Ingress adds host- and
path-based HTTP routing on top of a Service, but only an Ingress controller turns it into a
working proxy — with one installed, `curl -H 'Host: {{ING_HOST}}' http://<controller>{{ING_PATH}}`
would reach the same Pods.

Docs: https://kubernetes.io/docs/concepts/services-networking/ingress/
and https://kubernetes.io/docs/concepts/services-networking/service/#type-nodeport
