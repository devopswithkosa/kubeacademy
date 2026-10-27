# Task

The web shop in namespace `{{NS}}` is published with an Ingress named `shop`. The team is
moving to the **Gateway API** and wants the same behaviour, including **HTTPS**.

The cluster already provides the GatewayClass `{{GWCLASS}}`; use it for the new Gateway.

1. Create a **Gateway** named `shop-gateway` in namespace `{{NS}}` that uses the GatewayClass
   `{{GWCLASS}}`, has the hostname **`{{HOST}}`** and keeps the existing TLS and
   listener configuration of the Ingress `shop`
2. Create an **HTTPRoute** named `shop-route` in namespace `{{NS}}`, attached to
   `shop-gateway`, with the hostname **`{{HOST}}`**, that keeps the existing
   routing rules of the Ingress `shop`

> There is no Gateway controller in this cluster, so the Gateway will never become
> *Programmed* — only the resources' configuration is graded.

Docs: Concepts → Services, Load Balancing, and Networking → Gateway API
