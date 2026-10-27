# Why this matters

Writing secure `securityContext`s is pointless if anyone can still deploy a privileged Pod next
to yours. **Pod Security Admission** (built into the API server since 1.25) enforces one of three
Pod Security Standards per namespace, selected with labels:

| Level | Meaning |
|---|---|
| `privileged` | no restrictions |
| `baseline` | blocks known escalations (privileged, hostPath, hostNetwork…) |
| `restricted` | hardened: non-root, no capabilities, seccomp, no privilege escalation |

Each level can be applied in three **modes**: `enforce` (reject), `warn` (warn the user),
`audit` (annotate the audit log). The safe rollout is *warn + audit first, enforce later*.

Everything happens in the `psa-lab` namespace. Deployment `web` runs stock `nginx:1.27-alpine`
with no securityContext at all.
