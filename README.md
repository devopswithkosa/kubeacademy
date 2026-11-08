![KubeAcademy](assets/banner.svg)

![CKA tasks](https://img.shields.io/badge/CKA_tasks-39-326CE5?logo=kubernetes&logoColor=white)
![Troubleshooting](https://img.shields.io/badge/troubleshooting-18-E11D48?logo=kubernetes&logoColor=white)
![Video questions](https://img.shields.io/badge/video_questions-6-FF0000?logo=youtube&logoColor=white)
![Guided labs](https://img.shields.io/badge/guided_labs-40-8B5CF6?logo=kubernetes&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-22C55E)

# KubeAcademy

Practise Kubernetes on a **real cluster** in your browser, for free.

- 🎯 **Mock exams**: 8–9 random CKA-style questions, a 50-minute timer, automatic grading,
  and a score per topic telling you what to practise next.
- 🔧 **Troubleshooting**: something is broken, you find it and fix it.
- 🧭 **Guided labs**: 40 best practices, learned step by step.

🎲 Most questions are **randomised**: names, namespaces and values change every time, so you
learn the skill instead of memorising answers.

Everything runs from one command: **`lab`**.

---

## Contents

1. [Get started in 2 minutes](#1-get-started-in-2-minutes)
2. [Practise one question](#2-practise-one-question)
3. [Take a mock exam](#3-take-a-mock-exam)
4. [Guided labs](#4-guided-labs)
5. [Command cheat sheet](#5-command-cheat-sheet)
6. [How grading works](#6-how-grading-works)
7. [What's inside](#7-whats-inside)
8. [Add your own challenge](#8-add-your-own-challenge)
9. [Problems?](#9-problems)

---

## 1. Get started in 2 minutes

**Step 1.** Open the free Killercoda CKA playground and click **Start**:
👉 https://killercoda.com/playgrounds/scenario/cka

**Step 2.** Paste this into the terminal:

```bash
git clone https://github.com/devopswithkosa/kubeacademy.git ~/kubeacademy
cd ~/kubeacademy && ./lab install && source ~/.bashrc
```

**Step 3.** Type:

```bash
lab
```

A menu opens. Use **↑ ↓** to move and **Enter** to choose. That's all you need to know.

```
 ☸ KubeAcademy  ·  Home                          cluster ✔ 2/2 nodes Ready  ·  12/69 solved
 What would you like to do?

 ▸ Take a mock exam                    50 min │ Mock exam
   CKA exam questions                 5/19 ✔ │ 8-9 questions are drawn at random and
   Troubleshooting tickets            3/10 ✔ │ set up for you. Then a 50-minute clock
   Guided best-practice labs          4/40 ✔ │ starts...
   My progress & exam history                 │
   How KubeAcademy works                      │
   Exit to the shell                          │
 ↑↓ move  ·  ⏎ select  ·  Esc/← back  ·  / search  ·  q quit
```

> [!NOTE]
> A free Killercoda session lasts **1 hour**, and every new session is a fresh cluster.
> Repeat steps 1–2 each time.

---

## 2. Practise one question

No timer. Hints and solutions whenever you want them.

| Step | In the menu | Or type |
|:---:|---|---|
| 1 | **CKA exam questions** (or **Troubleshooting tickets**) → pick one → **Start** | `lab start hpa-autoscale` |
| 2 | The menu closes. Solve the task in the terminal with `kubectl` | |
| 3 | Type `lab` → **Check my work** | `lab check` |
| 4 | Stuck? **Get a hint** or **Show the solution** | `lab hint` · `lab solution` |
| 5 | Done? **Finish and clean up** | `lab cleanup` |

Under every task you'll see a grey line reminding you of these commands.

> [!IMPORTANT]
> Always **clean up** before starting another question. Only one can be active at a time.

### 🎬 Follow along with the videos

Every question in the [🔥 CKA EXAM QUESTIONS](https://www.youtube.com/playlist?list=PLBg2p-8yA4KU) playlist on
[DevOps with Kosa](https://www.youtube.com/@devopswithkosa) has a matching lab. Open **Video questions (YouTube)** in the menu, or:

```bash
lab start kosa-q1-recover-deployment-pv
```

The names and values match the video, and the video link is shown under the task.

---

## 3. Take a mock exam

| Step | In the menu | Or type |
|:---:|---|---|
| 1 | **Take a mock exam** → **Standard CKA mock** | `lab exam` |
| 2 | Wait 2–5 minutes while the questions are set up. Then the 50-minute clock starts | |
| 3 | Read a question | `lab q 1`, `lab q 2`, … |
| 4 | Solve it in the terminal with `kubectl` | |
| 5 | Mark a question to come back to | `lab flag 3` |
| 6 | See all questions and the time left | `lab status` (or `lab`) |
| 7 | Finish early, or just wait: it grades itself at 00:00 | `lab submit` |

**After the exam:**

| I want to… | In the menu | Or type |
|---|---|---|
| see my score | opens automatically | `lab results` |
| see what I got wrong and the solutions | pick a question → **Review** | `lab review` |
| practise one question again on its own | pick a question → **Practise this question again** | `lab retry 3` |
| clean up the cluster | **Reset** | `lab reset` |

> [!TIP]
> Start an exam with **60+ minutes** left in your Killercoda session. Every exam shows a
> **seed** number. `lab exam --seed 43780` gives you exactly the same questions again.

---

## 4. Guided labs

Each guided lab teaches one best practice in 3–5 small steps. Every step is checked before you
move on.

| Step | In the menu | Or type |
|:---:|---|---|
| 1 | **Guided best-practice labs** → pick one → **Start** | `lab start probes-liveness-readiness` |
| 2 | Do what the step says | |
| 3 | Check it. When it passes, the next step appears | `lab check` |
| 4 | Need the answer for this step? | `lab solution` |
| 5 | Finish | `lab cleanup` |

---

## 5. Command cheat sheet

**Anywhere**

| Command | Does |
|---|---|
| `lab` | open the menu |
| `lab where` | show what's active and what to type next |
| `lab list` | list every challenge |
| `lab progress` | what you've solved and past exam scores |
| `lab doctor` | check the cluster is ready |
| `lab help` | every command |

**Practising**

| Command | Does |
|---|---|
| `lab start <id>` | set up a challenge and show the task |
| `lab task` | show the task again |
| `lab check` | check your work |
| `lab hint` | next hint |
| `lab solution` | the answer, with an explanation |
| `lab cleanup` | finish and remove everything |

**During an exam**

| Command | Does |
|---|---|
| `lab q <n>` | read question n |
| `lab status` | time left and all questions |
| `lab flag <n>` | flag a question for later |
| `lab timer` | live countdown (open it in a second tab) |
| `lab submit` | grade now |

**After an exam**

| Command | Does |
|---|---|
| `lab results` | your score |
| `lab review` | each question, your checks and the solution |
| `lab retry <n>` | practise question n again |
| `lab history` | all past exams |
| `lab reset` | clean up the cluster |

---

## 6. How grading works

- Every question has several **checks**, roughly one per requirement in the task.
- You get **partial credit**: 3 of 4 checks passed earns 75% of that question's weight.
- **66%** overall is a pass, like the real CKA.
- Grading looks at the **result in the cluster**, not the commands you typed. Any correct
  solution scores.
- Doing nothing scores **0**. Rules like "don't change the image" only count once you've done
  some of the task.
- Questions that break the cluster on purpose (e.g. a broken API server) are graded first and
  then repaired, so they can't spoil the rest of your exam.
- After every exam you get a **score per domain** and a list of challenges to practise next.
  `lab progress` shows the same across all your exams.

---

## 7. What's inside

| Track | What you practise | Count |
|---|---|:---:|
| `cka` | **Cluster:** etcd backup & restore, kubeadm upgrade, certificates, RBAC, CSR users, static Pods, CRDs, Helm, Kustomize, drain, cri-dockerd. **Workloads:** HPA, sidecars, init containers, rollouts & rollback, ConfigMaps/Secrets, node affinity, taints, priority classes, CronJobs, PDBs, resources. **Networking:** NetworkPolicy (choose and write), Services, Ingress, Gateway API, DNS, TLS. **Storage:** PV/PVC, StorageClasses, StatefulSets | 39 |
| `youtube` | The questions from the **DevOps with Kosa** YouTube series, with the same names and values as each video so you can follow along: PV & PVC recovery, PriorityClass, StorageClass, cri-dockerd + sysctl, HPA stabilization window, resource requests split | 6 |
| `troubleshooting` | ImagePullBackOff, CrashLoopBackOff, OOMKilled, Pending (selector, memory, PVC), empty Services, probes, missing Secret keys, RBAC, blocking NetworkPolicies, CoreDNS, kubelet, kube-scheduler, controller-manager, broken kubeconfig, top CPU Pod, logs | 18 |
| `guided` | Probes, resources, rollouts, PDBs, affinity, security contexts, Pod Security, RBAC, network policies, StatefulSets, drain, etcd backup, Helm, Kustomize | 40 |

Full list with difficulty and times: **[docs/CATALOG.md](docs/CATALOG.md)**

---

## 8. Add your own challenge

```bash
lab new my-challenge --track community          # creates the folder from a template
# edit the files in challenges/community/my-challenge/
lab lint                                        # checks nothing is missing
lab selftest my-challenge                       # untouched, it must score 0
lab selftest --solve my-challenge               # with solve.sh, it must score 100%
lab start my-challenge                          # try it yourself
```

Every challenge is just a folder: `task.md`, `setup.sh`, `validate.sh`, `cleanup.sh`,
`solution.md`. The engine finds new folders by itself.
Step-by-step guide: **[docs/WRITING-CHALLENGES.md](docs/WRITING-CHALLENGES.md)**

---

## 9. Problems?

| Problem | Fix |
|---|---|
| `lab: command not found` | `cd ~/kubeacademy && ./lab install && source ~/.bashrc` |
| "is still set up, run lab cleanup first" | `lab cleanup` |
| "an exam is in progress" | `lab submit` to grade it, or `lab reset` to throw it away |
| The timer isn't in my prompt | `source ~/.bashrc` |
| The cluster is badly broken | Start a new Killercoda session (it's free) |

More: [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) · Detailed walkthrough: [GUIDE.md](GUIDE.md)

---

KubeAcademy is an independent learning project, not affiliated with the CNCF or the Linux
Foundation. These are practice scenarios, not real exam questions. · [MIT License](LICENSE)
