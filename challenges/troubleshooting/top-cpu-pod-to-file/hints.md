`kubectl top` shows live CPU and memory usage collected by metrics-server.
---
Restrict it to the right Pods with a label selector (`-l`) and let kubectl sort for you
(`--sort-by=cpu`). Not every busy Pod in the namespace carries that label.
---
`kubectl -n {{NS}} top pod -l app={{SEL_APP}} --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > {{FILE}}`
