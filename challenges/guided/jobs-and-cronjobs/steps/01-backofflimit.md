# Limit retries with backoffLimit

Create a Job **`flaky`** in `jobs-lab` that always fails, but gives up after **2 retries**:

- image `busybox:1.36`, command `sh -c 'echo failing; exit 1'`
- `backoffLimit: 2`, Pod `restartPolicy: Never`

Generate a skeleton, add `backoffLimit`, and apply it:

```bash
kubectl -n jobs-lab create job flaky --image=busybox:1.36 --dry-run=client -o yaml \
  -- sh -c 'echo failing; exit 1' > flaky.yaml
```

Watch it: 1 run + 2 retries = **3 failed Pods**, with back-off delays of 10 s, 20 s… between them.
After ~40 s the Job gets a `Failed` condition with reason `BackoffLimitExceeded`.

```bash
kubectl -n jobs-lab get pods -w
kubectl -n jobs-lab describe job flaky | grep -A3 Conditions
```

<!-- solution -->
```bash
kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: flaky
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: flaky
        image: busybox:1.36
        command: ["sh", "-c", "echo failing; exit 1"]
YAML
```

With `restartPolicy: OnFailure` the retries happen *inside* the same Pod (container restarts)
instead — still counted against `backoffLimit`.
