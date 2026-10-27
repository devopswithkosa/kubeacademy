`kubectl describe node {{WORKER}}` shows *Allocatable* and, under *Allocated resources*, what is already requested (including the {{REPLICAS}} current `{{DEPLOY}}` Pods).
---
Free per replica = (allocatable − requests of every **other** Pod on the node) ÷ {{REPLICAS}}, rounded down and capped at the limit (300m / 500Mi). Leave a little headroom.
---
A rolling update needs room for an extra Pod, which a full node doesn't have — the rollout gets stuck with a Pending Pod. Scale to 0 first, set the requests with `kubectl set resources`, then scale back to {{REPLICAS}}.
