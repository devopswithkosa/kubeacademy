# 🩺 Troubleshooting the simulator

> [!TIP]
> Start with **`lab doctor`**. It checks the API, nodes, ssh to the worker and the tools.

| Symptom | Fix |
|---|---|
| `cannot reach the Kubernetes API` | Wait until the Killercoda cluster finishes booting, then `kubectl get nodes`. |
| A setup step fails in an exam | It's excluded from your score. Read the log path shown (`~/.kubeacademy/exam/logs/<id>.setup.log`). Often a temporary image-pull or GitHub download problem. |
| `'<id>' is still set up. Run 'lab cleanup' first.` | One practice challenge at a time: `lab cleanup`. |
| `an exam is in progress` | `lab status`, `lab submit`, or `lab reset` to abandon it. |
| Prompt doesn't show the timer | `source ~/.bashrc` (or open a new tab). `lab timer` always works. |
| No warnings appear at 15/5/1 min | The background timer writes to `/dev/pts/*`; some web terminals don't show it. `lab timer` in a second tab. Grading at 0:00 still happens. |
| API server broken after an exam | `lab reset` runs every question's restore step. If it's still down, start a new session. |
| Node-level challenge fails on kind/minikube | Those need ssh between kubeadm nodes. Use Killercoda. |
| `this challenge needs: helm` | Install the tool, or skip — exam mode skips challenges whose requirements are missing. |

## 📂 Where state lives

```
~/.kubeacademy/
├── exam/          current exam (questions, logs, grading output)
├── results/       exam-<timestamp>.md / .tsv for every finished exam
├── state/<id>/    per-challenge backups (e.g. original manifests)
├── practice.env   active practice challenge
└── prompt.sh      prompt timer hook
```

Deleting `~/.kubeacademy` resets the simulator (but not the cluster — run `lab reset` / `lab cleanup` first).

## 🐞 Reporting a bug

Open an issue with: the challenge id, the output of `lab doctor`, and the relevant log from
`~/.kubeacademy/exam/logs` or `~/.kubeacademy/exam/grade`.
