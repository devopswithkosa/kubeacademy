# Why this matters

The **Gateway API** is the successor to Ingress. Ingress crams everything into one object plus
controller-specific annotations; the Gateway API splits responsibilities by role:

| Resource | Scope | Owned by | Says |
|---|---|---|---|
| **GatewayClass** | cluster | infrastructure provider | "this controller implements gateways" |
| **Gateway** | namespace | cluster operator | "listen on port 80 for these hosts" |
| **HTTPRoute** | namespace | app team | "send `/api` with header X to service Y, 90/10 split" |

Header matching, traffic splitting and cross-namespace rules are part of the **standard API**
instead of annotations, so they work the same on every implementation.

The Gateway API **CRDs v1.1.0 (standard channel)** have been installed if the cluster didn't
have them. **No Gateway controller is installed**, so nothing will actually proxy traffic and
`status` stays at *Waiting for controller*. This lab is about writing correct, API-validated
objects — the same YAML works once a controller (Cilium, Envoy Gateway, NGINX Gateway Fabric,
Istio, ...) is present.

Everything happens in the `gw-lab` namespace, where two Services exist: **`store-v1`** and
**`store-v2`** (port 80).
