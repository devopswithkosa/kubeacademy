`kubectl taint nodes <node> key=value:Effect` adds a taint. Check it with `kubectl describe node <node> | grep -i taint`.
---
Tolerations live in the Pod spec, next to `containers`. Generate the Pod skeleton with `kubectl run ... --dry-run=client -o yaml`.
---
A toleration only *allows* the Pod onto the tainted node. To be sure it lands there, add `nodeSelector: {kubernetes.io/hostname: <node>}` (or `nodeName`).
