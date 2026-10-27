# Why this matters

Pods without resource requests are scheduled blindly (the scheduler assumes they need nothing)
and Pods without limits can eat a whole node. You can't rely on every team remembering to set
them, so put a **LimitRange** in each namespace:

- `defaultRequest` / `default` — injected into containers that don't set requests / limits
- `max` / `min` — Pods outside the range are rejected at admission

LimitRange is applied by an admission plugin **when a Pod is created**; it never changes Pods
that already exist.

Everything happens in the `limits-lab` namespace. A Pod `legacy` (no resources) already runs there.
