# GatewayClass: who implements gateways

A **GatewayClass** is cluster-scoped and names the controller responsible for Gateways of that
class — like an IngressClass, or a StorageClass for traffic.

```bash
kubectl api-resources --api-group=gateway.networking.k8s.io
kubectl explain gatewayclass.spec
```

Create a GatewayClass named **`lab-gc`** with
`controllerName: example.com/gateway-controller`.

```bash
kubectl get gatewayclass lab-gc     # ACCEPTED: Unknown — no controller claims it
```

`controllerName` is a domain-prefixed path chosen by the implementation (for example
`io.cilium/gateway-controller`). Normally the provider ships the GatewayClass and you only
reference it.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: lab-gc
spec:
  controllerName: example.com/gateway-controller
```
