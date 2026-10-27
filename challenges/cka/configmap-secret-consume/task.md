# Task

An application in namespace `{{NS}}` reads its settings from a ConfigMap and its password
from a Secret.

1. Create a ConfigMap **`{{CM}}`** with these keys:
   - `LOG_LEVEL` = `{{LOG_LEVEL}}`
   - `APP_MODE` = `{{APP_MODE}}`
2. Create a generic Secret **`{{SECRET}}`** with the key `password` = `{{SECRET_VALUE}}`
3. Create a Pod **`{{POD}}`** with image `nginx:1.27-alpine` that:
   - exposes the ConfigMap key `LOG_LEVEL` as the environment variable **`{{ENVNAME}}`**
     (taken from the ConfigMap, not hard-coded)
   - mounts the Secret `{{SECRET}}` **read-only** at **`{{SECRET_MOUNT}}`**
   - mounts the ConfigMap `{{CM}}` as files at **`{{CONFIG_MOUNT}}`**
4. The Pod must be Running.

Docs: Tasks → Configure Pods and Containers → Configure a Pod to Use a ConfigMap
