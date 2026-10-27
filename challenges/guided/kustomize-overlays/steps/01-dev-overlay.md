# A dev overlay with namePrefix and labels

Look at what the base renders to — note the ConfigMap name gets a **hash suffix**:

```bash
cd ~/kustomize-lab
kubectl kustomize base
```

Create **`overlays/dev/kustomization.yaml`** that:

- uses `../../base` as its resource
- sets **`namePrefix: dev-`**
- adds the label **`env: dev`** *including selectors* (`labels` with `includeSelectors: true`)

Then preview and apply it:

```bash
kubectl kustomize overlays/dev          # dev-web, dev-web-config-<hash>, env: dev everywhere
kubectl apply -k overlays/dev
kubectl -n kustomize-lab get deploy,svc,cm
```

Why the selector label? Dev and prod will share a namespace. If both Deployments selected only
`app=web`, the `dev-web` Service would send traffic to prod Pods too. Adding `env` to the
selectors keeps each overlay's objects strictly separate. (`commonLabels` does the same but is
deprecated.)

Then run `lab check`.

<!-- solution -->
```bash
mkdir -p ~/kustomize-lab/overlays/dev
cat > ~/kustomize-lab/overlays/dev/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namePrefix: dev-
labels:
- pairs:
    env: dev
  includeSelectors: true
YAML
kubectl apply -k ~/kustomize-lab/overlays/dev
```
