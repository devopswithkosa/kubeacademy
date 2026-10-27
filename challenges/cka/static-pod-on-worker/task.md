# Task

A node-local service must keep running on `{{WORKER}}` even if the API server is unavailable, so it
has to be managed directly by that node's kubelet.

1. Create a **static Pod** named **`{{POD}}`** in namespace **`{{NS}}`** (the namespace exists)
   on node **`{{WORKER}}`**.
2. It runs one container with image **`{{IMAGE}}`**.
3. Put the manifest in the kubelet's static Pod directory on `{{WORKER}}` (find it from the kubelet
   configuration; don't change the kubelet config).
4. The Pod must be **Running**; it shows up in the API as `{{POD}}-{{WORKER}}`.

You can reach the node with `ssh {{WORKER}}`.

Docs: Tasks → Configure Pods and Containers → Create static Pods
