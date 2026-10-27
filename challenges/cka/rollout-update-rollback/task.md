# Task

The Deployment `{{APP}}` in namespace `{{NS}}` runs `nginx:{{OLD_TAG}}`.

1. Update the Deployment's container image to **`nginx:{{NEW_TAG}}`** and wait for the rollout to finish.
2. Record the reason for this revision in the `kubernetes.io/change-cause` annotation with
   exactly this text: **`{{CAUSE}}`**
   (it must show up in the rollout history for the new revision).
3. The new version turns out to be bad. **Roll the Deployment back to the previous revision**
   and wait until the rollback is complete.
4. After the rollback, save the output of
   `kubectl -n {{NS}} rollout history deployment {{APP}}` to **`{{HISTORY_FILE}}`**.

Do not change the number of replicas.

Docs: Concepts → Workloads → Workload Management → Deployments
