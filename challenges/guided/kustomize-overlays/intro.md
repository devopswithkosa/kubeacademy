# Why this matters

Copy-pasting the same YAML for dev, staging and prod drifts apart within weeks. **Kustomize**
(built into `kubectl` as `kubectl kustomize` / `kubectl apply -k`) keeps **one base** and
small **overlays** that only describe the *differences* — no templating language, just plain
YAML that is patched and transformed.

A base has been created for you in **`~/kustomize-lab/base`**:

```
~/kustomize-lab/base/
├── kustomization.yaml   namespace kustomize-lab, a configMapGenerator "web-config"
├── deployment.yaml      Deployment "web" (nginx:1.27-alpine, 1 replica, envFrom web-config)
└── service.yaml         Service "web"
```

You will build `overlays/dev` and `overlays/prod` next to it and deploy both into the
`kustomize-lab` namespace. Cleanup deletes the namespace and `~/kustomize-lab`.
