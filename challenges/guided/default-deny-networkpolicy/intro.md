# Why this matters

Kubernetes networking is **allow-all** by default: any Pod can reach any other Pod in any
namespace. One compromised Pod can then probe your databases and internal APIs directly.

The best practice is *default deny, explicit allow*:

1. a policy that selects **every** Pod in the namespace and allows no ingress
2. small policies that open exactly the paths the app needs — from whom, to whom, on which port

NetworkPolicies are additive: traffic is allowed if **any** policy selecting the Pod allows it.
They need a CNI that enforces them (this cluster runs Cilium).

Namespace `netpol-lab`:

- Deployment + Service `backend` (nginx on port 80)
- Deployment `frontend` (curl client, `app=frontend`) — should reach backend
- Pod `intruder` (`app=intruder`) — should not
- Pod `fake-prober` (`app=prober`) — should not

Namespace `netpol-lab-mon`: Pod `prober` (`app=prober`) — the monitoring system.

Right now everything can reach `backend`:

```bash
kubectl -n netpol-lab exec deploy/frontend -- curl -s -m 3 http://backend | head -4
kubectl -n netpol-lab exec intruder        -- curl -s -m 3 http://backend | head -4
```
