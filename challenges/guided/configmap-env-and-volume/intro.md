# Why this matters

A ConfigMap can reach a container in two ways, and they behave very differently when the
ConfigMap changes:

- **environment variables** (`env` / `envFrom`) are read once, when the container starts —
  they never change while it runs
- **mounted files** (a `configMap` volume) are updated by the kubelet in place, usually within
  a minute — but only if your app re-reads them (and never when mounted with `subPath`)

Knowing which one you use tells you whether a config change needs a rollout, and why "I changed
the ConfigMap and nothing happened" is the most common config question there is.

Everything in this lab happens in the `config-lab` namespace. A ConfigMap `app-config`
(`GREETING=hello`) and a Deployment `app` (1 busybox replica) exist; the app doesn't use the
ConfigMap yet.
