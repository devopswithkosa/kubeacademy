`kubectl create configmap <name> --from-literal=KEY=value ...` and `kubectl create secret generic <name> --from-literal=password=...` create both objects in one line each.
---
A single key becomes an env var with `env[].valueFrom.configMapKeyRef` (name + key). A whole ConfigMap or Secret becomes files with a `volumes[]` entry of type `configMap` / `secret` plus a `volumeMounts[]` entry.
---
Set `readOnly: true` on the Secret's `volumeMounts` entry. Verify with `kubectl exec {{POD}} -- printenv {{ENVNAME}}` and `kubectl exec {{POD}} -- cat {{SECRET_MOUNT}}/password`.
