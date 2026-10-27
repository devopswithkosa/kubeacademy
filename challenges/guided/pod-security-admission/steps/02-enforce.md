# Enforce, and see a Pod rejected

Turn on enforcement:

```bash
kubectl label namespace psa-lab pod-security.kubernetes.io/enforce=restricted
```

Existing Pods are **not** evicted. But anything new is checked — restart the Deployment:

```bash
kubectl -n psa-lab rollout restart deployment web
kubectl -n psa-lab get pods                      # no new Pod
kubectl -n psa-lab get events --field-selector reason=FailedCreate
```

The ReplicaSet's Pods are refused: *violates PodSecurity "restricted:latest":
allowPrivilegeEscalation != false, unrestricted capabilities, runAsNonRoot != true,
seccompProfile…*. That message is your to-do list. (Pinning
`pod-security.kubernetes.io/enforce-version=v1.33` keeps the rules from changing under you on
cluster upgrades.)

<!-- solution -->
```bash
kubectl label namespace psa-lab pod-security.kubernetes.io/enforce=restricted
kubectl -n psa-lab rollout restart deployment web
```
