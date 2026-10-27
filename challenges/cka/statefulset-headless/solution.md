# Solution

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{SVC}}
  namespace: {{NS}}
spec:
  clusterIP: None            # headless
  selector:
    app: {{STS}}
  ports:
  - name: web
    port: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: {{STS}}
  namespace: {{NS}}
spec:
  serviceName: {{SVC}}
  replicas: {{REPLICAS}}
  selector:
    matchLabels:
      app: {{STS}}
  template:
    metadata:
      labels:
        app: {{STS}}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - name: web
          containerPort: 80
        volumeMounts:
        - name: {{CLAIM}}
          mountPath: {{MOUNT_PATH}}
  volumeClaimTemplates:
  - metadata:
      name: {{CLAIM}}
    spec:
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: {{SIZE}}
```

```bash
kubectl apply -f sts.yaml
kubectl -n {{NS}} rollout status statefulset {{STS}}
kubectl -n {{NS}} get pods,pvc                    # {{STS}}-0.. and {{CLAIM}}-{{STS}}-0.. Bound
kubectl -n {{NS}} run dns-test --rm -i --restart=Never --image=busybox:1.36 -- \
  nslookup {{STS}}-0.{{SVC}}.{{NS}}.svc.cluster.local
```

**Why:** a StatefulSet gives each Pod a stable ordinal name and, through `serviceName`, a stable
DNS name `<pod>.<service>.<namespace>.svc.cluster.local` — but only if that Service is
**headless** (`clusterIP: None`), so DNS returns the Pod addresses instead of one virtual IP.
`volumeClaimTemplates` creates one PVC per Pod (`<template>-<sts>-<ordinal>`); with no
`storageClassName` the default class (`local-path`, `WaitForFirstConsumer`) provisions each
volume once its Pod is scheduled. The PVCs are kept when Pods are rescheduled or the
StatefulSet is scaled down, so a Pod always gets its own data back.

Docs: https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/
