# 🎯 Exam mode

```bash
lab exam                                  # 8 or 9 random CKA-style questions, 50 minutes
lab exam --seed 42                        # same question set as anyone else using seed 42
lab exam --track "cka troubleshooting"    # mix in troubleshooting tickets
lab exam --count 5 --minutes 25           # a short sprint
```

## ⚙️ What happens

1. **Selection** — questions are shuffled with a seed and picked under a few rules so the set is
   fair on a single cluster:
   - at most one *disruptive* question (one that breaks the API server, kubelet or DNS)
   - never two questions from the same *group* (e.g. a node taint and a "fill the node" question)
   - at most three questions from the same domain, so topics stay mixed
2. **Setup** — every question's environment is prepared before the clock starts (2-5 min).
   Questions that break the cluster are set up last. If a setup fails, that question is
   excluded from the score and you're told which log to read.
3. **The clock** — 50 minutes start. A background timer warns every terminal at 15, 5 and 1
   minute(s). Your prompt shows `[exam 42:10]` after `source ~/.bashrc`.
4. **Grading** — at 0:00 (or on `lab submit`) every question's validator runs. Disruptive questions are
   graded first and the cluster is repaired straight after, so a broken API server doesn't zero
   the rest of your exam.

## ⏱️ During the exam

| Command | |
|---|---|
| `lab q 3` | show question 3 (weight, domain, task) |
| `lab status` | time left + list (flagged questions show ⚑) |
| `lab timer` | live countdown — open a second Killercoda tab for it |
| `lab flag 3` | flag/unflag for review |
| `lab submit` | finish early |

Use the docs like in the real exam: https://kubernetes.io/docs, https://kubernetes.io/blog,
https://helm.sh/docs, https://gateway-api.sigs.k8s.io.

## 🏆 Scoring

- Each question has a **weight** (shown as % of the exam).
- Each question has several **checks**. You get partial credit: `weight × passed / total`.
- **66%** overall passes, like the CKA.

> [!IMPORTANT]
> Grading checks the *result* in the cluster, not how you got there. Any valid solution scores.

```
  #    Task                                     Domain           Checks   Score
  Q1   HorizontalPodAutoscaler with scale-down  workloads        7/7      ✔ 7.00 / 7
  Q2   kube-apiserver can't reach etcd          troubleshooting  2/4      ~ 4.00 / 8
  ...
  TOTAL: 74%  —  PASS (pass mark 66%)
```

## 📈 After the exam

| Command | |
|---|---|
| `lab results` | scorecard again |
| `lab review` | each question with your passed/failed checks and the full solution |
| `lab retry <n>` | practise question n again on its own (cleans up the exam, keeps your results) |
| `lab history` | every exam you've taken, with a markdown report per exam |
| `lab reset` | clean the cluster for the next attempt |

Reports are saved in `~/.kubeacademy/results/exam-<timestamp>.md` — handy to paste into notes or share.

## 🎛️ Settings

| Env var | Default | |
|---|---|---|
| `PASS_MARK` | 66 | pass threshold in % |
| `MAX_PER_DOMAIN` | 3 | topic mix rule |
| `KA_HOME` | `~/.kubeacademy` | state + results folder |
