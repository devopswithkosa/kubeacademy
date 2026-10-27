# Why this matters

An image tag is a *pointer*, not a version. `:latest` (or no tag at all) points at whatever was
pushed last; even `nginx:1.27-alpine` moves with every patch release. Two nodes can therefore
run different code under the same Pod spec, a rollback can "roll back" to new code, and nobody
can say exactly what ran yesterday.

`imagePullPolicy` decides when the kubelet contacts the registry, and its default depends on
the tag. A **digest** (`@sha256:...`) is the only reference that can never change.

Everything in this lab happens in the `images-lab` namespace. A Deployment `web` (2 replicas,
`nginx:1.27-alpine`) is running.
