The logs are clean, so the application isn't crashing by itself. Who else can restart a container?
---
`kubectl -n {{NS}} describe pod <pod>` — the Events say which check fails and on which port.
---
nginx listens on port 80. Change `livenessProbe.httpGet.port` from {{WRONG_PORT}} to 80 (keep the probe).
