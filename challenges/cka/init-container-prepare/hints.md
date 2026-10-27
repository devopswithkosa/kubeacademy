Generate the Pod with `kubectl run {{APP}} --image=nginx:1.27-alpine --dry-run=client -o yaml`, then add `initContainers:` and `volumes:`.
---
Declare one `emptyDir: {}` volume and mount it in **both** containers — anywhere in the init container, at `{{WEB_ROOT}}` in nginx.
---
The init container's command can be `["sh", "-c", "echo '{{CONTENT}}' > /work/index.html"]` when the volume is mounted at `/work`.
