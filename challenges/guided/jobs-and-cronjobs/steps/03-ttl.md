# Let finished Jobs delete themselves

Finished Jobs (and their Pods) stay forever unless someone deletes them. Set
`ttlSecondsAfterFinished` and the TTL controller removes the Job — and its Pods, via cascading
deletion — that many seconds after it completes or fails.

Create a Job **`tidy`**:

- image `busybox:1.36`, command `sh -c 'echo done'`
- `ttlSecondsAfterFinished: 300`

Run `lab check` within 5 minutes of it finishing (afterwards it is gone — that's the point; just
create it again). For a quick demo, try a second Job with `ttlSecondsAfterFinished: 10` and watch
it vanish with `kubectl -n jobs-lab get jobs -w`.

<!-- solution -->
```bash
kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: tidy
spec:
  ttlSecondsAfterFinished: 300
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: tidy
        image: busybox:1.36
        command: ["sh", "-c", "echo done"]
YAML
```
