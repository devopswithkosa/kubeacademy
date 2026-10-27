# Preferred anti-affinity: a soft spread

See where the Pods are now:

```bash
kubectl -n affinity-lab get pods -o wide
```

Add a **preferred** anti-affinity rule to `web` (weight `100`, `topologyKey:
kubernetes.io/hostname`, matching `app: web`) and scale it to **4** replicas:

```bash
kubectl -n affinity-lab edit deployment web
kubectl -n affinity-lab scale deployment web --replicas=4
kubectl -n affinity-lab get pods -o wide
```

All 4 Pods run — two per node. A preferred rule only *scores* nodes; when every node already
has an `app=web` Pod the scheduler still places the Pod somewhere. That's usually what you want
for stateless apps: spread when possible, never block scaling.

<!-- solution -->
```yaml
    spec:
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              topologyKey: kubernetes.io/hostname
              labelSelector:
                matchLabels:
                  app: web
```

`affinity:` goes under the Pod template's `spec:`, next to `tolerations:`. Then:

```bash
kubectl -n affinity-lab scale deployment web --replicas=4
```
