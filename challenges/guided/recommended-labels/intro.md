# Why this matters

Labels are how Kubernetes *finds* things: Services pick their Pods, Deployments own their
ReplicaSets, NetworkPolicies and PDBs target workloads — all by label selector. Labels are also
how *you* find things: `kubectl get pods -l ...`, dashboards, cost reports.

Kubernetes defines a shared vocabulary under the `app.kubernetes.io/` prefix so that every
tool (Helm, dashboards, monitoring) understands your objects the same way:

| Label | Example | Meaning |
|---|---|---|
| `app.kubernetes.io/name` | `frontend` | the application |
| `app.kubernetes.io/instance` | `shop-prod` | this installation of it |
| `app.kubernetes.io/version` | `1.27` | the version running |
| `app.kubernetes.io/component` | `web` | its role in the architecture |
| `app.kubernetes.io/part-of` | `shop` | the bigger system it belongs to |
| `app.kubernetes.io/managed-by` | `kubectl` | the tool that manages it |

Everything in this lab happens in the `labels-lab` namespace. Two Deployments — `frontend`
(nginx) and `backend` (httpd) — are running with nothing but an ad-hoc `app=` label.
