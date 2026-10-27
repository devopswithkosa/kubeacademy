# Solution

```bash
kubectl -n {{NS}} create configmap {{CM}} \
  --from-literal=LOG_LEVEL={{LOG_LEVEL}} --from-literal=APP_MODE={{APP_MODE}}
kubectl -n {{NS}} create secret generic {{SECRET}} --from-literal=password={{SECRET_VALUE}}

kubectl -n {{NS}} run {{POD}} --image=nginx:1.27-alpine --dry-run=client -o yaml > pod.yaml
```

Edit `pod.yaml`:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: {{POD}}
  namespace: {{NS}}
spec:
  containers:
  - name: {{POD}}
    image: nginx:1.27-alpine
    env:
    - name: {{ENVNAME}}
      valueFrom:
        configMapKeyRef:
          name: {{CM}}
          key: LOG_LEVEL
    volumeMounts:
    - name: secret-vol
      mountPath: {{SECRET_MOUNT}}
      readOnly: true
    - name: config-vol
      mountPath: {{CONFIG_MOUNT}}
  volumes:
  - name: secret-vol
    secret:
      secretName: {{SECRET}}
  - name: config-vol
    configMap:
      name: {{CM}}
```

```bash
kubectl apply -f pod.yaml
kubectl -n {{NS}} exec {{POD}} -- printenv {{ENVNAME}}
kubectl -n {{NS}} exec {{POD}} -- cat {{SECRET_MOUNT}}/password
kubectl -n {{NS}} exec {{POD}} -- ls {{CONFIG_MOUNT}}
```

**Why:** `configMapKeyRef` copies a single key into an environment variable when the container
starts (it won't change later). A `configMap` or `secret` volume turns every key into a file
named after the key, and the kubelet keeps those files up to date. `readOnly: true` on the
mount says explicitly that the container may not write to the credentials.

Docs: https://kubernetes.io/docs/tasks/configure-pod-container/configure-pod-configmap/
and https://kubernetes.io/docs/concepts/configuration/secret/#using-secrets-as-files-from-a-pod
