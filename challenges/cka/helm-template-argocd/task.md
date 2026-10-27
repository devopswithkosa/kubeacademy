# Task

The platform team wants to review the Argo CD manifests before anything is installed. The Argo CD
CRDs are managed separately, so they must **not** be part of the rendered output.

1. Add the official Argo CD Helm repository under the name `argocd`:
   `https://argoproj.github.io/argo-helm`
2. Create the namespace `{{NS}}`.
3. Use Helm to render (template) the `argo-cd` chart, version **7.7.3**, for the `{{NS}}` namespace.
4. Configure the chart so that **no CustomResourceDefinitions** are rendered.
5. Save the rendered manifest to `~/{{OUT_FILE}}`.

You do not need to install the chart.

Docs: https://helm.sh/docs/helm/helm_template/
