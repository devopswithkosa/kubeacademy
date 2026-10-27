# Solution

Read the existing Ingress first:

```bash
kubectl -n {{NS}} get ingress shop -o yaml
# host {{HOST}}, tls secret shop-tls, path {{ING_PATH}} (Prefix) -> shop-web:{{SVC_PORT}}
```

Then write both objects (`kubectl explain gateway.spec.listeners` helps with field names):

```bash
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: shop-gateway
  namespace: {{NS}}
spec:
  gatewayClassName: nginx-class
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: {{HOST}}
    tls:
      mode: Terminate
      certificateRefs:
      - kind: Secret
        name: shop-tls
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop-route
  namespace: {{NS}}
spec:
  parentRefs:
  - name: shop-gateway
  hostnames:
  - {{HOST}}
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: {{ING_PATH}}
    backendRefs:
    - name: shop-web
      port: {{SVC_PORT}}
EOF
kubectl -n {{NS}} get gateway,httproute
```

**Why:** the Gateway API splits what an Ingress mixes together. The **Gateway** owns the
listener — protocol, port, hostname and TLS certificate (what the Ingress `tls:` block did) —
and the **HTTPRoute** owns the routing rules (the Ingress `rules:`), attaching to the
Gateway through `parentRefs`. `Prefix` in an Ingress is `PathPrefix` in an HTTPRoute.

Docs: https://kubernetes.io/docs/concepts/services-networking/gateway/
and https://gateway-api.sigs.k8s.io/guides/migrating-from-ingress/
