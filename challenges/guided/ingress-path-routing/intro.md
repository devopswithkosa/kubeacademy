# Why this matters

Exposing every app with its own NodePort or LoadBalancer gets messy and expensive fast. An
**Ingress** lets one entry point (an *ingress controller*) route HTTP requests to many Services
by **host name** and **path**. The Ingress object is only a set of rules — nothing happens until
a controller that watches its **IngressClass** turns those rules into proxy configuration.

For this lab the **ingress-nginx** controller (v1.11.3, bare-metal manifest) has been installed
in the `ingress-nginx` namespace if the cluster didn't already have it. On bare metal it is
exposed through a **NodePort** Service, so you reach it at `<node-ip>:<nodeport>`.

Everything else happens in the `ingress-lab` namespace, where two Deployments and Services are
running: **`app1`** and **`app2`** (port 80). Each answers any path with its own name, so you can
see which backend served a request.
