A headless Service is a normal Service with `clusterIP: None`. The StatefulSet points at it with `spec.serviceName`.
---
`volumeClaimTemplates` sits at the StatefulSet's `spec` level (next to `template`); its `metadata.name` ({{CLAIM}}) is the name you use in the container's `volumeMounts`. Leave out `storageClassName` to use the default class.
---
`kubectl -n {{NS}} get pvc` should list `{{CLAIM}}-{{STS}}-0`… as Bound. Test DNS with `kubectl -n {{NS}} run t --rm -i --restart=Never --image=busybox:1.36 -- nslookup {{STS}}-0.{{SVC}}.{{NS}}.svc.cluster.local`.
