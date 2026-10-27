# Task

The manifests for the `{{APP}}` service are managed with Kustomize. A base (Deployment + Service,
image `nginx:{{BASE_TAG}}`) is in **`~/kustomize/{{APP}}/base`**.

Create a production overlay in **`~/kustomize/{{APP}}/overlays/prod`** that uses that base and:

1. Prefixes all resource names with **`prod-`**
2. Runs **{{REPLICAS}}** replicas
3. Uses the image tag **`{{TAG}}`** (same `nginx` image)
4. Adds the label **`env=prod`** to all resources and to the Pods

Then apply the overlay with `kubectl apply -k` so that the objects are created in the namespace
**`{{NS}}`** (create it). All Pods must be Ready.

Don't change the files in `base/`.

Docs: Tasks → Manage Kubernetes Objects → Declarative Management of Kubernetes Objects Using Kustomize
