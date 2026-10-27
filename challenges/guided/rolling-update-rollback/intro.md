# Why this matters

A Deployment replaces Pods gradually. Two knobs decide how: **maxSurge** (how many *extra*
Pods may exist during the update) and **maxUnavailable** (how many of the desired Pods may be
missing). Together with a readiness probe they decide whether a bad release takes your app
down or just stalls harmlessly.

Kubernetes also keeps old ReplicaSets around as **revisions**, so going back is one command
instead of a frantic re-deploy — as long as you know which revision is which.

Everything in this lab happens in the `rollout-lab` namespace. A Deployment `web` (4 replicas,
`nginx:1.26-alpine`, with a readiness probe) and a Service `web` are running.
