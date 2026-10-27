# Task

The Deployment `{{CLIENT}}` (namespace `{{WEB_NS}}`) must call the Deployment `{{API}}`
(namespace `{{DATA_NS}}`, Service `{{API}}` on port 80).

The security team has prepared three candidate NetworkPolicies in **`~/netpol-options/`**.

1. Review the three files
2. Deploy **only** the policy that allows `{{CLIENT}}` to reach `{{API}}` in the
   **least permissive** way
3. Do not modify the policy files, and don't create any other NetworkPolicy

Afterwards `{{CLIENT}}` must still get an HTTP 200 from `http://{{API}}.{{DATA_NS}}`, and nothing
else should be able to reach `{{API}}`.

Docs: Concepts → Services, Load Balancing, and Networking → Network Policies
