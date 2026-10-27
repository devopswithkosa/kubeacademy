Look at the Deployment's `volumes` and the `{{MAIN}}` container's `volumeMounts` — the shared volume already exists.
---
Add a second entry under `spec.template.spec.containers` (or a native sidecar under `initContainers` with `restartPolicy: Always`) that mounts the volume `logs` at `/var/log`.
---
`command: ["/bin/sh", "-c", "tail -F {{LOGFILE}}"]`, then `kubectl -n {{NS}} logs deploy/{{APP}} -c {{SIDECAR}}`.
