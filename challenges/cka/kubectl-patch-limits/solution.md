# Solution

```bash
kubectl -n {{NS}} patch deployment {{DEPLOY}} -p '
{"spec":{"template":{"spec":{"containers":[
  {"name":"nginx","resources":{"limits":{"cpu":"{{CPU_LIMIT}}","memory":"{{MEM_LIMIT}}"}}}
]}}}}'

kubectl -n {{NS}} rollout status deployment {{DEPLOY}}
kubectl -n {{NS}} get deploy {{DEPLOY}} -o jsonpath='{.spec.template.spec.containers[0].resources}{"\n"}'
```

A JSON patch works too, as long as it only touches the two limit fields:

```bash
kubectl -n {{NS}} patch deployment {{DEPLOY}} --type=json -p '[
  {"op":"replace","path":"/spec/template/spec/containers/0/resources/limits/cpu","value":"{{CPU_LIMIT}}"},
  {"op":"replace","path":"/spec/template/spec/containers/0/resources/limits/memory","value":"{{MEM_LIMIT}}"}]'
```

**Why:** a strategic merge patch merges lists of containers by their `name` key and leaves
every field you don't mention alone, so `requests` stay as they are. Changing the Pod template
triggers a rolling update; with the default `maxUnavailable: 25%` (rounded down to 0 for two
replicas) the Deployment keeps both replicas available while the new Pods start.

Docs: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/update-api-object-kubectl-patch/
