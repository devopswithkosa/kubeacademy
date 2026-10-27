# Task

The Pods with label `app={{APP}}` in namespace `{{NS}}` (Service `{{APP}}`, port {{PORT}})
must be isolated. Write a new NetworkPolicy named **`{{POLICY}}`** in namespace `{{NS}}` that
applies to all Pods with label **`app={{APP}}`** and:

**Ingress** — allow traffic **only** from Pods with label **`role={{ROLE}}`** that run in
namespace **`{{CLIENT_NS}}`**, and only on **TCP {{PORT}}**.

**Egress** — allow traffic **only** to:
- DNS: **UDP and TCP port 53**
- Pods in namespace **`{{DB_NS}}`** on **TCP {{DB_PORT}}** (Service `db.{{DB_NS}}`)

Everything else, in and out of the `{{APP}}` Pods, must be blocked. Do not change the
existing workloads or their labels, and don't create other NetworkPolicies.

Useful for testing: `{{CLIENT_NS}}` has the Deployments `client` (`role={{ROLE}}`) and
`batch-runner` (`role=batch`); the `{{APP}}` Pods contain `wget`.

Docs: Concepts → Services, Load Balancing, and Networking → Network Policies
