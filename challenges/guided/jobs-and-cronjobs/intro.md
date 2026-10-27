# Why this matters

A Job with default settings retries a broken command **6 times** with growing back-off, can run
**forever** if it hangs, and leaves its finished Pods lying around. A CronJob with defaults will
happily start a second run while the first is still going, piling up overlapping work.

A few fields fix all of that:

| Field | Protects against |
|---|---|
| `backoffLimit` | endless retries of a command that will never succeed |
| `activeDeadlineSeconds` | a hung Job running (and holding resources) forever |
| `ttlSecondsAfterFinished` | finished Jobs and Pods cluttering the namespace |
| `concurrencyPolicy: Forbid` | overlapping CronJob runs |
| `successfulJobsHistoryLimit` / `failedJobsHistoryLimit` | unbounded CronJob history |

Everything happens in the empty `jobs-lab` namespace.
