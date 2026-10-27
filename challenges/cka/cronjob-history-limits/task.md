# Task

Create a CronJob named **`{{CRONJOB}}`** in namespace `{{NS}}`:

1. Schedule: **`{{SCHEDULE}}`**
2. One container with image **`busybox:1.36`** that prints exactly **`{{MESSAGE}}`** (e.g. with `echo`)
3. A new run must **not** start while the previous one is still running
4. Keep **{{SUCCESS_LIMIT}}** successful and **{{FAILED_LIMIT}}** failed Jobs in the history
5. If a run could not start on time, it may still start up to **{{STARTING_DEADLINE}} seconds** late
6. Every Job it creates retries at most **{{BACKOFF}}** times (`backoffLimit`) and is stopped
   after **{{ACTIVE_DEADLINE}} seconds** (`activeDeadlineSeconds`)

Then, without waiting for the schedule, create a Job named **`{{JOB}}`** from the CronJob.
It must complete successfully.

Docs: Concepts → Workloads → Workload Management → CronJob
