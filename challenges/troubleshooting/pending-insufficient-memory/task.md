# Task

**Ticket #4471 — {{NS}} team:** "We copied the manifests of `{{APP}}` from production to this
cluster. The Deployment in namespace `{{NS}}` has {{REPLICAS}} replicas, but all its Pods are
stuck in **Pending**. We measured the app: it never uses more than 50Mi."

1. Find out why the Pods are not scheduled.
2. Set the **memory request** of container `app` to exactly **`{{MEM_REQ}}`**.
3. The container must keep a **memory limit**, and the limit must not be lower than the
   request.
4. Don't change the number of replicas or the image. All {{REPLICAS}} replicas must be Running
   and Ready.
