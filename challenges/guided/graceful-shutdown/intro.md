# Why this matters

Pods are deleted all the time: rolling updates, scale-downs, node drains. When that happens
Kubernetes does two things **at the same time**:

1. removes the Pod from Service endpoints (kube-proxy / CNI / ingress controllers catch up
   over the next second or so), and
2. runs the container's `preStop` hook, then sends **SIGTERM** to PID 1.

After `terminationGracePeriodSeconds` (default 30) anything still running gets **SIGKILL**.

So an app that ignores SIGTERM makes every rollout and drain 30 seconds slower and then gets
killed mid-work anyway; and an app that exits *instantly* on SIGTERM can still drop requests
that were routed to it before the endpoint change propagated. Graceful shutdown fixes both.

Everything in this lab happens in the `shutdown-lab` namespace:

- Deployment `worker` — a busybox shell loop that does **not** handle SIGTERM
- Deployment `web` + Service `web` — nginx, 2 replicas, no shutdown handling
