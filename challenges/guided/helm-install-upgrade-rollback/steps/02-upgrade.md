# Upgrade with a new value

Scale the release to **3 replicas** by overriding `replicaCount`:

```bash
helm upgrade web ~/helm-lab/web -n helm-lab --set replicaCount=3
helm -n helm-lab get values web          # USER-SUPPLIED VALUES: replicaCount: 3
helm -n helm-lab history web             # revision 2
```

Change values through Helm, not with `kubectl scale` or `kubectl edit`: the next
`helm upgrade` would silently overwrite manual changes. For anything beyond a value or two,
keep the overrides in a file (`-f values-prod.yaml`) under version control.

Then run `lab check`.

<!-- solution -->
```bash
helm upgrade web ~/helm-lab/web -n helm-lab --set replicaCount=3
```
