# Task

**Ticket #4851 — CI team:** "The `{{RUNNER}}` in the `{{NS}}` namespace has to list the
{{RESOURCE}} in `{{NS}}` before every job. Its logs only show **forbidden** errors."

1. Find out why the API server rejects the `{{RUNNER}}` requests.
2. Grant the ServiceAccount `{{SA}}` in `{{NS}}` exactly what it needs, with **least
   privilege**:
   - a Role named **`{{ROLE}}`** in namespace `{{NS}}` allowing `get`, `list` and `watch`
     on `{{RESOURCE}}`;
   - a RoleBinding named **`{{BINDING}}`** in namespace `{{NS}}` that binds it to the
     ServiceAccount `{{SA}}`.
3. Don't grant anything else (no other resources or verbs, nothing outside `{{NS}}`), and keep
   `{{RUNNER}}` running as `{{SA}}`.
