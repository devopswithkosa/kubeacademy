# Why this matters

On a shared cluster, one team's runaway Deployment (or a `replicas: 500` typo) can starve
everybody else. A **ResourceQuota** caps the *total* CPU, memory and object counts a namespace
may consume. It is enforced at admission time: a Pod that would exceed the quota is simply
refused by the API server.

A quota on `requests.cpu`/`limits.memory` has a side effect that surprises people: every new Pod
in the namespace **must declare** those requests/limits, or it is rejected.

Everything happens in the `quota-lab` namespace. A Deployment `shop` (2 replicas, no resources
set) is already running.
