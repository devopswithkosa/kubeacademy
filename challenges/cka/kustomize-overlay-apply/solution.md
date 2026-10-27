# Solution

```bash
mkdir -p ~/kustomize/{{APP}}/overlays/prod
cat > ~/kustomize/{{APP}}/overlays/prod/kustomization.yaml <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namespace: {{NS}}
namePrefix: prod-
labels:
- pairs:
    env: prod
  includeSelectors: true
replicas:
- name: {{APP}}
  count: {{REPLICAS}}
images:
- name: nginx
  newTag: "{{TAG}}"
EOF

kubectl kustomize ~/kustomize/{{APP}}/overlays/prod      # preview
kubectl create namespace {{NS}}
kubectl apply -k ~/kustomize/{{APP}}/overlays/prod
kubectl -n {{NS}} get deploy,svc,pods --show-labels
```

`commonLabels: {env: prod}` works too (it is deprecated in Kustomize v5 but still supported).
Without `namespace:` in the overlay, `kubectl apply -k <dir> -n {{NS}}` puts the objects in
`{{NS}}` as well.

**Why:** Kustomize never edits the base; the overlay describes *changes* that are applied when the
manifests are built. `replicas` and `images` match the resource and image names from the base,
`namePrefix` renames every resource (and fixes up references such as the Service selector),
and `labels` with `includeSelectors: true` (like `commonLabels`) adds the label to the Pod
template and selectors too, so the Pods carry it.

Docs: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/
