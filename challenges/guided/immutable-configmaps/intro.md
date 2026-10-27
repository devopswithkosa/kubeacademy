# Why this matters

Editing a ConfigMap in place is risky: Pods that mount it pick up the change at different
moments, Pods that use it as env vars don't pick it up at all until they restart, and there is
no history to roll back to. And the kubelet has to watch every mounted ConfigMap for changes,
which costs API server resources in big clusters.

Marking a ConfigMap (or Secret) **`immutable: true`** removes all of that: the data can't be
changed, the kubelet stops watching it, and every config change becomes a **new, versioned
ConfigMap** referenced by the Pod template — i.e. a normal rollout that you can watch and undo.

Everything in this lab happens in the `immutable-lab` namespace. A mutable ConfigMap
`app-config` (`LOG_LEVEL=info`) and a Deployment `app` that loads it with `envFrom` exist.
