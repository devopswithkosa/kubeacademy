# Task

The Deployment `{{DEPLOY}}` in namespace `{{NS}}` runs nginx, but its Pod template doesn't
declare any ports.

1. Update the Deployment so that its container exposes port **80**, named **`{{PORT_NAME}}`**,
   protocol **TCP**
2. Create a Service named **`{{SVC}}`** in namespace `{{NS}}` that exposes the
   container port 80 over **TCP** on Service port **{{SVC_PORT}}**, type **NodePort**, with node port
   **{{NODE_PORT}}**
3. Both replicas must be reachable through `http://<any node IP>:{{NODE_PORT}}`

Docs: Concepts → Services, Load Balancing, and Networking → Service
