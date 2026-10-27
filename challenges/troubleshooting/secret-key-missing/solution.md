# Solution

1. Diagnose:

```bash
kubectl -n {{NS}} get pods                       # CreateContainerConfigError
kubectl -n {{NS}} describe pod <pod> | tail -5
# Error: couldn't find key {{SKEY}} in Secret {{NS}}/{{SECRET}}
kubectl -n {{NS}} describe secret {{SECRET}}     # username, and a look-alike key with "_"
```

2. Add the missing key to the Secret (the Deployment stays untouched):

```bash
kubectl -n {{NS}} patch secret {{SECRET}} -p '{"stringData":{"{{SKEY}}":"{{SVALUE}}"}}'
# or: kubectl -n {{NS}} edit secret {{SECRET}}   (data values must be base64:
#     echo -n '{{SVALUE}}' | base64)
```

3. The kubelet retries on its own within a few seconds; deleting the Pods makes it instant:

```bash
kubectl -n {{NS}} delete pod -l app={{APP}}
kubectl -n {{NS}} rollout status deploy {{APP}}
kubectl -n {{NS}} exec deploy/{{APP}} -- printenv {{ENV_VAR}}   # {{SVALUE}}
```

**Why:** environment variables from `secretKeyRef` are resolved by the kubelet when it creates
the container. If the Secret or the key is missing (and `optional: true` isn't set), the
kubelet can't build the container config and reports **CreateContainerConfigError** — the
container never starts, so there are no logs to read. `stringData` lets you write plain text;
the API server base64-encodes it into `data`.

Docs: https://kubernetes.io/docs/concepts/configuration/secret/#using-secrets-as-environment-variables
