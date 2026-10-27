# HTTPRoute: path + header matching

An **HTTPRoute** attaches to a Gateway through `parentRefs` and lists **rules**: each rule has
`matches` and `backendRefs`. Inside **one** match entry, the conditions are ANDed; separate
match entries are ORed. The most specific match wins.

Create an HTTPRoute named **`store`** in `gw-lab`:

- `parentRefs`: Gateway `lab-gw`
- `hostnames`: `store.lab.local`
- rule 1 — path **PathPrefix `/api`** **and** header **`x-canary: "true"`** → Service
  **`store-v2`** port 80
- rule 2 — everything else (PathPrefix `/`) → Service **`store-v1`** port 80

```bash
kubectl -n gw-lab get httproute store -o yaml     # see the defaults the API server added
```

Note the defaults: header matches are `type: Exact`, a rule without `matches` gets
`PathPrefix /`, and `backendRefs[].weight` defaults to 1. Port is mandatory for a Service
backend — the CRD's validation rejects the route without it.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: store
  namespace: gw-lab
spec:
  parentRefs:
  - name: lab-gw
  hostnames:
  - store.lab.local
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /api
      headers:
      - name: x-canary
        value: "true"
    backendRefs:
    - name: store-v2
      port: 80
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: store-v1
      port: 80
```

`path` and `headers` are in the **same** list item, so both must match.
