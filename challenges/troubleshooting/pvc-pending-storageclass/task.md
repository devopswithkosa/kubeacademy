# Task

**Ticket #4733 — {{NS}} team:** "Our new database Deployment `{{DEPLOY}}` in the `{{NS}}`
namespace never started. Its Pod has been **Pending** since it was created."

1. Find out why the Pod of the Deployment `{{DEPLOY}}` can't start.
2. Fix it so the PersistentVolumeClaim **`{{PVC}}`** ({{SIZE}}, ReadWriteOnce) is
   provisioned by the cluster's **default StorageClass**. Keep the claim name; the
   Deployment must keep using `{{PVC}}`.
3. The `{{DEPLOY}}` Deployment must be available with 1 replica.

> There is no data to keep yet — the volume was never created.
