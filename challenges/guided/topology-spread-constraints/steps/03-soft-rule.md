# ScheduleAnyway is a soft rule

Change `whenUnsatisfiable` to **ScheduleAnyway** (keep the node cordoned):

```bash
kubectl -n topology-lab patch deployment web --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"ScheduleAnyway"}]'
kubectl -n topology-lab rollout status deployment web
kubectl -n topology-lab get pods -o wide
```

The change is a new revision, so the Deployment rolls out — and now every new Pod lands on
{{CONTROLPLANE}}, because skew is only a *preference* in scoring. All 6 run, completely
unbalanced. That's the trade-off: `ScheduleAnyway` never blocks you, `DoNotSchedule` never
lets the spread degrade.

<!-- solution -->
```bash
kubectl -n topology-lab patch deployment web --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"ScheduleAnyway"}]'
```
