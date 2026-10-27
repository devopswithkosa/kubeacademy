# Solution

```bash
kubectl -n {{NS}} top pod                                   # everything, including {{DECOY}}-*
kubectl -n {{NS}} top pod -l app={{SEL_APP}} --sort-by=cpu  # only the labelled Pods
# NAME                CPU(cores)   MEMORY(bytes)
# {{BURNER}}   150m         0Mi
# ...

kubectl -n {{NS}} top pod -l app={{SEL_APP}} --sort-by=cpu --no-headers \
  | head -1 | awk '{print $1}' > {{FILE}}
cat {{FILE}}                                                # {{BURNER}}
```

**Why:** `kubectl top` reads the Metrics API (`metrics.k8s.io`) served by metrics-server,
which scrapes the kubelets every few seconds. The `{{DECOY}}` Pod burns even more CPU, but it
doesn't carry `app={{SEL_APP}}` — the label selector is what makes the answer correct, and
`--no-headers` + `awk` keeps the file to the bare name.

Docs: https://kubernetes.io/docs/reference/kubectl/generated/kubectl_top/kubectl_top_pod/
