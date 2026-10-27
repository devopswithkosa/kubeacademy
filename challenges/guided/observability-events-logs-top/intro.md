# Why this matters

When something breaks, guessing is slow. Kubernetes gives you three built-in signals, and
knowing which one answers which question is most of troubleshooting:

| Question | Tool |
|---|---|
| *What did Kubernetes do / fail to do?* (scheduling, image pulls, probes, kills) | **events** — `kubectl get events`, `kubectl describe` |
| *What did my application say?* | **logs** — `kubectl logs` (`--previous`, `-c`, `-l`, `--since`) |
| *Who is using the CPU and memory?* | **metrics** — `kubectl top` (needs metrics-server) |

Everything happens in the `obs-lab` namespace, where several Deployments are running — and
some are not healthy. metrics-server has been installed for you if the cluster didn't have one
(`kubectl top` can take a minute or two to return data).

```bash
kubectl -n obs-lab get pods
```
