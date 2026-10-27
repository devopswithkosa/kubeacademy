A Pod that is Pending **without any events** has never been looked at. Which component
writes `FailedScheduling` events and sets `spec.nodeName`?
---
`kubectl -n kube-system get pods` — check the `kube-scheduler-{{CONTROLPLANE}}` Pod, then
`kubectl -n kube-system describe pod kube-scheduler-{{CONTROLPLANE}}` and `kubectl -n kube-system logs ...`
(or `crictl ps -a | grep scheduler` + `crictl logs <id>`).
---
It is a static Pod: compare `/etc/kubernetes/manifests/kube-scheduler.yaml` with what exists on
the node (`ls /etc/kubernetes/`, `which kube-scheduler` in the image). Look for `{{BROKEN_TEXT}}`.
