An overlay is just a folder with its own `kustomization.yaml` whose `resources:` points at
`../../base`. Preview the result with `kubectl kustomize <dir>` before applying.
---
The kustomization fields you need: `namePrefix`, `replicas`, `images` (with `newTag`),
`labels` (or the older `commonLabels`) and optionally `namespace`.
---
`replicas` and `images` refer to the names in the base: `- name: {{APP}}` / `count: {{REPLICAS}}`
and `- name: nginx` / `newTag: "{{TAG}}"`. Then `kubectl create ns {{NS}}` and
`kubectl apply -k ~/kustomize/{{APP}}/overlays/prod`.
