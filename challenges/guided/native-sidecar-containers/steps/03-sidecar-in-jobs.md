# Fix a Job that never completes

Look at the Job `batch-regular`: the worker finishes in ~6 seconds, but the Job never completes.

```bash
kubectl -n sidecar-lab get job,pods
```

The shipper is a *regular* container, so the Pod only finishes when **every** container exits —
and `tail -F` never does. This is the problem native sidecars were built to solve: the kubelet
stops them automatically once all regular containers have finished.

1. Create a Job **`batch-native`** with the same worker, but the `shipper` as a native sidecar
   (in `initContainers` with `restartPolicy: Always`).
2. Delete the broken Job `batch-regular`.

Start from the old spec if you like:

```bash
kubectl -n sidecar-lab get job batch-regular -o yaml > batch.yaml
```

The shipper is stopped with SIGTERM after the worker exits; `tail` running as PID 1 ignores it,
so expect up to 30 s (the grace period) before the Job shows `Complete`.

<!-- solution -->
```bash
kubectl -n sidecar-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: batch-native
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      initContainers:
      - name: shipper
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -F /data/out.log"]
        volumeMounts:
        - name: data
          mountPath: /data
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "for i in 1 2 3; do echo processed batch $i >> /data/out.log; sleep 2; done"]
        volumeMounts:
        - name: data
          mountPath: /data
      volumes:
      - name: data
        emptyDir: {}
YAML
kubectl -n sidecar-lab delete job batch-regular
kubectl -n sidecar-lab wait --for=condition=complete job/batch-native --timeout=90s
```

Takeaways:

- native sidecar = `initContainers` entry with `restartPolicy: Always`
- it starts before the app, restarts if it crashes, and never blocks Pod/Job completion
- keep regular multi-container Pods for containers that are truly *peers* of the app
