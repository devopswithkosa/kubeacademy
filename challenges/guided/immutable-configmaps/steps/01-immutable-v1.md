# Create an immutable, versioned ConfigMap

Create `app-config-v1` with `LOG_LEVEL=info` and `immutable: true`, then point the Deployment
at it instead of `app-config`:

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config-v1
  namespace: immutable-lab
immutable: true
data:
  LOG_LEVEL: info
YAML
kubectl -n immutable-lab edit deployment app      # envFrom -> app-config-v1
kubectl -n immutable-lab rollout status deployment app
```

Now try to change it:

```bash
kubectl -n immutable-lab patch configmap app-config-v1 -p '{"data":{"LOG_LEVEL":"debug"}}'
# ... field is immutable when `immutable` is set
```

Note that `immutable` is a top-level field (next to `data`), and it is one-way: you can't set
it back to `false` — only delete the ConfigMap.

<!-- solution -->
Apply the ConfigMap above, then:

```bash
kubectl -n immutable-lab patch deployment app --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/envFrom/0/configMapRef/name","value":"app-config-v1"}]'
```
