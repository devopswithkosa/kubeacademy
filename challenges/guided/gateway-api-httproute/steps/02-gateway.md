# Gateway: the entry point

A **Gateway** is an instance of a GatewayClass: it declares *listeners* (port, protocol,
optional hostname) and which namespaces may attach routes to it. Operators own it; app teams
don't need to touch it.

Create a Gateway named **`lab-gw`** in `gw-lab`:

- `gatewayClassName: lab-gc`
- one listener named **`http`**, **port 80**, **protocol HTTP**
- allow routes from the **Same** namespace only

```bash
kubectl -n gw-lab get gateway lab-gw            # PROGRAMMED: Unknown (no controller)
kubectl -n gw-lab describe gateway lab-gw       # "Waiting for controller"
```

`allowedRoutes` is the security boundary: with `from: Same` a route in another namespace
cannot hijack this Gateway. (`All` or a namespace `Selector` opens it up deliberately.)

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: lab-gw
  namespace: gw-lab
spec:
  gatewayClassName: lab-gc
  listeners:
  - name: http
    port: 80
    protocol: HTTP
    allowedRoutes:
      namespaces:
        from: Same
```
