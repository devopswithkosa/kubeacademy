`kubectl describe node {{WORKER}}` shows *Allocatable* and, under *Allocated resources*, what is already requested, including the {{REPLICAS}} current `{{DEPLOY}}` Pods. Don't count those.
---
Per replica = (allocatable − requests of every **other** Pod on the node) ÷ {{REPLICAS}}, rounded **down**, and never above the limit (300m / 500Mi). Leave a little headroom.
---
A rolling update needs room for one extra Pod. On a full node that Pod stays Pending and the rollout gets stuck. Scale to 0, `kubectl set resources`, then scale back to {{REPLICAS}}.
