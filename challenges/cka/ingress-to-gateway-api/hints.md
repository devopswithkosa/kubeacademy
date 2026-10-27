Start by reading what you have to reproduce: `kubectl -n {{NS}} get ingress shop -o yaml`. Note the host, TLS secret, path, path type and backend.
---
An Ingress with a `tls:` section serves HTTPS on port 443. In a Gateway that is a listener with `protocol: HTTPS`, `port: 443` and a `tls.certificateRefs` entry pointing at the Secret.
---
In the HTTPRoute, `parentRefs` attaches it to the Gateway, an Ingress `pathType: Prefix` becomes `path.type: PathPrefix`, and the backend becomes `backendRefs: [{name: shop-web, port: <the Ingress backend port>}]`.
