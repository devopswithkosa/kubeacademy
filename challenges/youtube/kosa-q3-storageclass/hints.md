There is no `kubectl create storageclass` command — write the YAML (copy it from the docs page) and `kubectl apply` it.
---
The default flag is the annotation `storageclass.kubernetes.io/is-default-class`. `kubectl get sc` marks the current default with `(default)`.
---
`kubectl patch storageclass <name> -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'` — and the same with `"false"` for the class that was default before.
