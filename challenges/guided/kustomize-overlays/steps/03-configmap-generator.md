# configMapGenerator: config changes that roll out

The base generates ConfigMap `web-config` with `LOG_LEVEL=info`. In the **prod** overlay,
**merge** a different value into it: `LOG_LEVEL=warn`.

```bash
kubectl kustomize overlays/prod | grep -A3 'kind: ConfigMap'   # a NEW hash suffix
kubectl apply -k overlays/prod
kubectl -n kustomize-lab get cm
kubectl -n kustomize-lab rollout status deploy prod-web
```

Why the hash? A Deployment doesn't notice when a ConfigMap it references changes, so Pods
keep the old values until someone restarts them. Kustomize appends a hash of the content to
the name and rewrites every reference — new content means a **new name**, which changes the Pod
template and triggers a normal **rolling update** (and makes rollback possible, because the old
ConfigMap still exists).

Then run `lab check`.

<!-- solution -->
Add to `~/kustomize-lab/overlays/prod/kustomization.yaml`:

```yaml
configMapGenerator:
- name: web-config
  behavior: merge
  literals:
  - LOG_LEVEL=warn
```

```bash
kubectl apply -k ~/kustomize-lab/overlays/prod
```
