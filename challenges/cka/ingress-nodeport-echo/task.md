# Task

A Deployment named `echo` runs in namespace `{{NS}}`. Its container listens on port 8080.

1. Expose the Deployment `echo` with a Service named **`{{SVC}}`** of type **`NodePort`**,
   using Service port **{{SVC_PORT}}** (forwarding to container port 8080)
2. Create an Ingress named **`echo`** in namespace `{{NS}}` that serves
   **`http://{{ING_HOST}}{{ING_PATH}}`** (path type `Prefix`) from `{{SVC}}` on port {{SVC_PORT}}
3. Check that the Service answers through the node port:

```bash
curl http://<NODE_IP>:<NODE_PORT>{{ING_PATH}}
```

> There is no Ingress controller in this cluster; the Ingress object is graded on its
> configuration, the NodePort on a real request.

Docs: Concepts → Services, Load Balancing, and Networking → Service / Ingress
