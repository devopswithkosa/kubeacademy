# Why this matters

Without probes, Kubernetes only knows whether your *process* is running — not whether it can
serve traffic. A **readiness** probe controls whether a Pod receives Service traffic. A
**liveness** probe decides whether the container should be restarted. Mixing them up is one of
the most common causes of outages: a too-strict liveness probe restarts healthy-but-busy apps.

Everything in this lab happens in the `probes-lab` namespace. A Deployment `api` and a Service
`api` are already running — with no probes at all.
