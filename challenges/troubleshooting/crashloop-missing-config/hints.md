`kubectl -n {{NS}} logs <pod> --previous` shows the output of the last crashed container.
---
Compare the file the command reads with what the ConfigMap actually contains: `kubectl -n {{NS}} exec` won't work, but `kubectl -n {{NS}} get cm {{CM}} -o yaml` will.
---
Each ConfigMap key becomes a file name. Rename the key, or map it with `items: [{key: {{CM_KEY}}, path: {{CONF_FILE}}}]` in the volume.
