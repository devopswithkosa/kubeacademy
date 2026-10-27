# Spread evenly with maxSkew

Add a topology spread constraint to `web` and scale it to **4** replicas:

- `maxSkew: 1`, `topologyKey: kubernetes.io/hostname`, `whenUnsatisfiable: DoNotSchedule`
- `labelSelector` matching `app: web`
- `matchLabelKeys: ["pod-template-hash"]`

```bash
kubectl -n topology-lab edit deployment web
kubectl -n topology-lab get pods -o wide
```

`matchLabelKeys: ["pod-template-hash"]` makes the scheduler count only Pods of the *same
revision*. Without it, old Pods that are about to be deleted during a rolling update are
counted too, and the new revision can end up unbalanced once they're gone.

When 4 Pods are running, 2 per node, run `lab check`.

<!-- solution -->
```yaml
spec:
  replicas: 4
  template:
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: kubernetes.io/hostname
        whenUnsatisfiable: DoNotSchedule
        labelSelector:
          matchLabels:
            app: web
        matchLabelKeys:
        - pod-template-hash
```

`topologySpreadConstraints:` goes under the Pod template's `spec:`, next to `tolerations:`.
