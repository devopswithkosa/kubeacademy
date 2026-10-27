# Your first session: a walkthrough

This guide walks you through a first session, showing what you'll see at each step. It takes about
20 minutes. You can also read it in the terminal with `lab guide`.

---

## Part 1: Set up (2 minutes)

1. Open https://killercoda.com/playgrounds/scenario/cka and click **Start**.
   You get a terminal on a machine called `controlplane`. A second machine, `node01`, is the worker.

2. Paste:

   ```bash
   git clone https://github.com/devopswithkosa/kubeacademy.git ~/kubeacademy
   cd ~/kubeacademy && ./lab install && source ~/.bashrc
   ```

3. Check the cluster is ready:

   ```bash
   lab doctor
   ```

   You should see green ticks for `kubectl`, the API server and both nodes.

---

## Part 2: Practise your first question (10 minutes)

1. Type `lab`. The menu opens.

2. Press **↓** to **Troubleshooting tickets** and press **Enter**.

3. Move to **CrashLoopBackOff: worker can't find its config**. The right side shows the task.
   Press **Enter**, then **Enter** again on **Start this challenge**.

4. The menu closes and the task is printed. At the bottom there's a grey line of commands:

   ```
   ------------------------------------------------------------
     lab check → check  ·  lab hint → a nudge  ·  lab solution → answer  ·  lab cleanup → finish  ·  lab → menu
   ```

5. Investigate with `kubectl`, for example:

   ```bash
   kubectl -n orders get pods
   kubectl -n orders logs deploy/order-worker --previous
   ```

6. Stuck? `lab hint` gives one small nudge. Run it again for the next one.

7. When you think it's fixed, run `lab check`. Every requirement shows ✔ or ✘:

   ```
     ✔ Rollout completes
     ✔ 2 replicas are available
     ✔ A worker logs 'worker started'
     ...
     All 6 checks passed
   ```

8. Run `lab cleanup`. The challenge is removed and marked ✔ solved in the menu.

> [!TIP]
> Want to see the answer and the explanation? `lab solution`. Every solution ends with a **Why**
> section. That's the part worth remembering.

---

## Part 3: Take a mock exam (55 minutes)

> [!IMPORTANT]
> Check that your Killercoda session has **at least 60 minutes** left before you start.

1. Type `lab` → **Take a mock exam** → **Standard CKA mock** → **Yes**.

2. Setup runs for 2–5 minutes, then you see your questions:

   ```
     #    Task                                         Domain           Weight
     Q1   Add a log-shipping sidecar                   workloads         12%
     Q2   Render Argo CD with Helm, without its CRDs   architecture      10%
     ...
   ```

3. Run `source ~/.bashrc` once. Your prompt now shows the time left: `[exam 49:12]`.

4. Read a question with `lab q 1`. Under every question there's a grey line:

   ```
     Time left: 48:40
   ------------------------------------------------------------
     lab q 2 → next  ·  lab q 9 → back  ·  lab flag 1 → flag  ·  lab status → all questions  ·  lab submit → grade now
   ```

5. Work through the questions. Skip hard ones with `lab flag 3` and come back later.

6. At 00:00 the exam grades itself. Or finish early with `lab submit`.

7. Your score appears:

   ```
     Q1   Add a log-shipping sidecar               workloads        8/8      ✔ 7.00 / 7
     Q2   Render Argo CD with Helm, without its... architecture     3/7      ~ 2.57 / 6
     ...
     TOTAL: 71%  —  PASS (pass mark 66%)
   ```

8. Learn from it:
   - `lab review` goes through every question with your checks and the solution.
     Press **Enter** for the next question, **b** to go back, **r** to practise that question again.
   - `lab retry 2` cleans up the exam and sets up question 2 alone, so you can practise it with
     hints.
   - `lab reset` cleans everything up. Do this before starting anything else.

---

## Part 4: A guided lab (10 minutes)

1. `lab` → **Guided best-practice labs** → **Liveness vs readiness probes** → **Start**.
2. Read step 1, do it, then run `lab check`. When it passes, step 2 appears.
3. `lab solution` shows the answer for the current step only.
4. Finish with `lab cleanup`.

---

## Cleaning up: cheat sheet

| Situation | Type |
|---|---|
| finished or gave up on a practice question | `lab cleanup` |
| finished an exam, or want to abandon one | `lab reset` |
| "is still set up, run lab cleanup first" | `lab cleanup` |
| "an exam is in progress" | `lab submit` (grade it) or `lab reset` (throw it away) |
| not sure what's active | `lab where` |
| the cluster is badly broken | start a new Killercoda session |

---

## Tips for exam speed

```bash
alias k=kubectl                                          # already set on Killercoda
k config set-context --current --namespace=<namespace>   # stop typing -n every time
export do="--dry-run=client -o yaml"                     # k create deploy web --image=nginx $do > web.yaml
```

- Challenges never use the `default` namespace. Read the task for the right one.
- Files a challenge gives you (like `~/netpol-options/`) are in your home folder: `cd ~`.
- Use the Kubernetes docs (https://kubernetes.io/docs) like you would in the real exam.
