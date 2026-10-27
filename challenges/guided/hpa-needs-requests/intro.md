# Why this matters

A HorizontalPodAutoscaler scales on **utilization**, and utilization is measured as a percentage
of the container's CPU **request**. No request means there is nothing to divide by: the HPA shows
`<unknown>` and never scales — silently. This is the number one reason "the autoscaler doesn't
work". Requests are also what the scheduler uses to place Pods, so setting them is good practice
for every workload, autoscaled or not.

Everything in this lab happens in the `hpa-lab` namespace. A Deployment `web` (nginx) and a
Service `web` are already running — with **no resource requests**. metrics-server has been
installed for you if the cluster didn't have one (it can take a minute before `kubectl top`
works).
