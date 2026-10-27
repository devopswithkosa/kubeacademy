# Stop hung Jobs with activeDeadlineSeconds

`backoffLimit` does nothing for a Job that *hangs* instead of failing. `activeDeadlineSeconds`
is a hard wall-clock limit for the whole Job: when it expires, all its Pods are killed.

Create a Job **`deadline`** that simulates a hang:

- image `busybox:1.36`, command `sleep 300`
- `activeDeadlineSeconds: 15`

```bash
kubectl -n jobs-lab get job deadline -w
```

After 15 s the Job is marked `Failed` with reason `DeadlineExceeded` and its Pod is terminated.
`activeDeadlineSeconds` wins over `backoffLimit` — no more retries once the deadline passes.

<!-- solution -->
```bash
kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: deadline
spec:
  activeDeadlineSeconds: 15
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: deadline
        image: busybox:1.36
        command: ["sleep", "300"]
YAML
```
