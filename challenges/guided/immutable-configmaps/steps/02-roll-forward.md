# Change config = new version + rollout

The app needs `LOG_LEVEL=debug`. Instead of editing, create **`app-config-v2`** (immutable,
`LOG_LEVEL=debug`) and point the Deployment at it:

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config-v2
  namespace: immutable-lab
immutable: true
data:
  LOG_LEVEL: debug
YAML
kubectl -n immutable-lab patch deployment app --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/envFrom/0/configMapRef/name","value":"app-config-v2"}]'
kubectl -n immutable-lab rollout status deployment app
kubectl -n immutable-lab logs deploy/app
```

Because the *name* changed, the Pod template changed — so the config change is an ordinary
rolling update: gradual, health-checked, visible in `rollout history`. No forgotten restarts.
Kustomize's `configMapGenerator` and many Helm charts produce exactly this pattern, with a
content hash as the suffix.

<!-- solution -->
Apply `app-config-v2` as shown, then:

```bash
kubectl -n immutable-lab patch deployment app --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/envFrom/0/configMapRef/name","value":"app-config-v2"}]'
```
