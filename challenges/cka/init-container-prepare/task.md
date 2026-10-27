# Task

Create a Pod named **`{{APP}}`** in namespace `{{NS}}`:

1. An **init container** named **`{{INIT_NAME}}`** (image `busybox:1.36`) writes the text
   **`{{CONTENT}}`** into a file `index.html` on a shared **`emptyDir`** volume
2. The main container (image **`nginx:1.27-alpine`**) mounts the same volume at
   **`{{WEB_ROOT}}`** and serves it on port 80
3. The Pod must be Running, and an HTTP request to the Pod on port 80 must return exactly
   `{{CONTENT}}`

Docs: Concepts → Workloads → Pods → Init Containers
