# Why this matters

By default every Pod gets an API token mounted at
`/var/run/secrets/kubernetes.io/serviceaccount/token`. Most apps (web servers, databases,
workers) **never talk to the Kubernetes API** — for them that token is pure risk: anyone who
gets a shell or a file-read bug in the Pod can use it against the API server with whatever
permissions the ServiceAccount has, today or after someone adds a RoleBinding tomorrow.

`automountServiceAccountToken: false` turns it off:

- on the **ServiceAccount** — default for every Pod using it
- on the **Pod spec** — overrides the ServiceAccount, in either direction

Everything happens in the `automount-lab` namespace:

- ServiceAccount `web`, Deployment `web` (nginx) using it
- Deployment `metrics-agent` (nginx) using the `default` SA
- Deployment `api-client` (curl) using SA `web` — this one genuinely calls the API
