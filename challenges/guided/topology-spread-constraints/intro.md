# Why this matters

Pod anti-affinity answers "may these two Pods share a node?" — it can't express "keep the
replicas *balanced*". With 6 replicas on 2 nodes, a required rule allows only 2 Pods, and a
preferred one happily accepts 5 + 1.

**topologySpreadConstraints** describe balance directly: `maxSkew: 1` on
`kubernetes.io/hostname` means "the busiest node may have at most one more matching Pod than
the emptiest". `whenUnsatisfiable` chooses between a hard rule (`DoNotSchedule`) and a soft
one (`ScheduleAnyway`). The same field works for zones (`topology.kubernetes.io/zone`), which
is where it really shines in production.

Everything in this lab happens in the `topology-lab` namespace. A Deployment `web` (2 replicas)
is running; its Pods tolerate the control-plane taint so {{CONTROLPLANE}} and {{WORKER}} are
both usable. One step cordons {{WORKER}}; the lab uncordons it again, and so does
`lab cleanup`.
