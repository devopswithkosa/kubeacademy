Every namespace has the label `kubernetes.io/metadata.name=<name>` — use it in a `namespaceSelector`. Set `policyTypes: [Ingress, Egress]` so both directions are restricted.
---
For "role={{ROLE}} Pods **in** {{CLIENT_NS}}" put `namespaceSelector` and `podSelector` in the **same** `from` item (no second `-`). For egress you need two rules: one with only `ports` (53 UDP + TCP), one with `to` + `ports` for {{DB_NS}}.
---
Test from both sides: `kubectl -n {{CLIENT_NS}} exec deploy/client -- wget -qO- -T 3 http://{{APP}}.{{NS}}:{{PORT}}` and `kubectl -n {{NS}} exec deploy/{{APP}} -- wget -qO- -T 3 http://db.{{DB_NS}}:{{DB_PORT}}`.
