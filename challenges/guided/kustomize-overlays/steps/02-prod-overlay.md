# A prod overlay: replicas and image tag

Create **`overlays/prod/kustomization.yaml`**:

- resource `../../base`, **`namePrefix: prod-`**, label **`env: prod`** including selectors
- **3 replicas** using the `replicas` field (refer to the base name `web`)
- pin the image with the `images` transformer: image **`nginx`** → **`newTag: 1.27.3-alpine`**

```bash
kubectl kustomize overlays/prod | grep -E 'name:|replicas|image:'
kubectl apply -k overlays/prod
kubectl -n kustomize-lab get deploy -L env
```

The `replicas` and `images` fields are *transformers*: they change one value without a patch
file, and `images` rewrites every container that uses that image — the same mechanism CI
pipelines use (`kustomize edit set image`) to promote a new build.

Then run `lab check`.

<!-- solution -->
```bash
mkdir -p ~/kustomize-lab/overlays/prod
cat > ~/kustomize-lab/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namePrefix: prod-
labels:
- pairs:
    env: prod
  includeSelectors: true
replicas:
- name: web
  count: 3
images:
- name: nginx
  newTag: 1.27.3-alpine
YAML
kubectl apply -k ~/kustomize-lab/overlays/prod
```
