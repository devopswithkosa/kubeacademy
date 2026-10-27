# Task

The `{{APP}}` Deployment in the `{{NS}}` namespace writes its access log to
`{{LOGFILE}}` inside the Pod, so nothing shows up in `kubectl logs`.

Update the Deployment `{{APP}}` so that every Pod also runs a sidecar container that streams
that log file to its standard output:

1. Container name: `{{SIDECAR}}`
2. Image: `busybox:stable`
3. Command: `/bin/sh -c "tail -F {{LOGFILE}}"`
4. The sidecar must read the **same** log volume that the existing `{{MAIN}}` container writes to,
   mounted at `/var/log`.
5. Do not change the existing `{{MAIN}}` container.

When you're done, `kubectl -n {{NS}} logs deploy/{{APP}} -c {{SIDECAR}}` must show the log lines.

Docs: Concepts → Workloads → Pods → Sidecar Containers
