# Task

Node `{{WORKER}}` is being reserved for workloads that hold a special permission.

1. Taint node `{{WORKER}}` so that ordinary Pods can no longer be scheduled on it:
   key **`{{TAINT_KEY}}`**, value **`{{TAINT_VALUE}}`**, effect **`NoSchedule`**
2. In the existing namespace `{{NS}}`, create a Pod named **`{{POD}}`** using the
   image **`nginx:1.27-alpine`** that carries the matching toleration
3. `{{POD}}` must be **Running on `{{WORKER}}`**

Docs: Concepts → Scheduling, Preemption and Eviction → Taints and Tolerations
