# ✍️ Writing challenges

Every challenge is a folder. Drop a new folder into `challenges/<track>/` and the engine
finds it — nothing to register.

```bash
lab new my-crashloop --track community          # task challenge
lab new my-best-practice --track guided --guided  # step-by-step guided lab
lab lint                                          # structural checks (no cluster needed)
lab start my-crashloop                            # try it on a real cluster
```

## 🛤️ Tracks

| Track | What goes there | Exam-eligible |
|---|---|---|
| `cka` | CKA-style tasks: one clear goal, exam phrasing | yes |
| `troubleshooting` | Something is broken; find and fix it | yes |
| `guided` | Best-practice walkthroughs, several checked steps | no |
| `community` | Your own / contributors' challenges (any style) | optional |

Create more tracks just by making a folder. `lab exam --track "cka troubleshooting"` draws from several.

## 🧩 Task challenge layout

```
challenges/cka/hpa-autoscale/
├── challenge.conf   metadata (required)
├── task.md          what the candidate reads (required)
├── setup.sh         builds the starting state (required)
├── validate.sh      grades the result (required)
├── cleanup.sh       removes everything (required)
├── solution.md      worked answer + why (required)
├── hints.md         progressive hints separated by '---' lines (optional)
├── vars.sh          picks names/values for a random variant (optional, recommended)
├── solve.sh         reference solution for `lab selftest --solve` (required for EXAM=true)
└── restore.sh       repairs the cluster (required when DISRUPTIVE=true)
```

## 🎲 Variants (vars.sh)

Every run can get different names and values, so people learn the skill instead of memorising
`kubectl` lines. A variant is picked when the challenge is set up and kept until cleanup.

```bash
#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       billing payments ledger        # one of these
choose APP      invoice-api ledger-api
number REPLICAS 2 4                            # integer in [2, 4]
derive SVC      "$APP-svc"                     # built from earlier values
fixed  IMAGE    nginx:1.27-alpine              # constant, still usable in the text
```

- In **task.md, hints.md, solution.md** (and guided steps) write `{{NS}}`, `{{REPLICAS}}`, …
- In **setup.sh, validate.sh, solve.sh, cleanup.sh, restore.sh** use `$NS`, `$REPLICAS`, …
  The values are exported for you; don't hard-code them.
- Names must be UPPERCASE. `lab lint` runs vars.sh and fails if a `{{NAME}}` isn't defined.
- In exam mode the values come from the exam seed, so `lab exam --seed 42` replays the same exam.
- Vary what changes the *answer*: names, namespaces, sizes, ports, counts. Keep each option
  realistic and keep the difficulty the same across options.
- `choose`, `number` and `derive` set variables directly. Don't wrap them in `$(...)`, because
  bash reseeds `$RANDOM` in subshells and the variant would no longer be reproducible.

## ✅ Reference solutions (solve.sh)

`solve.sh` applies the answer from solution.md automatically, so `lab selftest --solve` can prove
the validator gives **100%** for a correct solution:

```bash
#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" scale deployment demo --replicas="$REPLICAS"
wait_deploy "$NS" demo
```

- No prompts and no editors. Use `kubectl patch`/`apply`/`set`, `sed -i`, heredocs.
- **Wait** until the result has settled (rollouts, Pods Ready, API server back) before exiting.
- Use the same approach as solution.md. If several answers are valid, pick the most common one.
- Guided labs have one per step: `steps/NN-name.solve.sh`.

### 🏷️ challenge.conf

```bash
TITLE="HorizontalPodAutoscaler with scale-down window"
DOMAIN="workloads"     # troubleshooting | architecture | networking | workloads | storage | security | operations
DIFFICULTY="medium"    # easy | medium | hard
WEIGHT=7               # relative exam weight; real CKA tasks are ~4-13%
MINUTES=6              # expected solving time
TAGS="hpa autoscaling"
EXAM=true              # may be drawn in exam mode
GROUP=""               # never picked together with another challenge in the same GROUP
DISRUPTIVE=false       # breaks control plane / a node -> must ship restore.sh
REQUIRES=""            # commands that must exist, e.g. "helm openssl"
VIDEO=""               # walkthrough link
AUTHOR=""
```

**GROUP** exists because exam mode runs every question on one cluster. Use it when two
challenges would interfere:

| Group | Members | Why |
|---|---|---|
| `control-plane` | API server / etcd / kubelet / CoreDNS breakage | only one cluster-breaking task at a time |
| `scheduling` | taints, "divide the node's resources" tasks | a taint or a full node blocks other tasks' Pods |
| `storage` | default StorageClass changes, PV/PVC binding | changing the default breaks other PVC binding |
| `node-config` | package/sysctl/containerd changes on a node | they touch the same files |

### 📜 Scripts

All scripts run with `bash`, from the engine, with these variables set:

| Variable | Meaning |
|---|---|
| `KA_LIB` | path to `lib/` — always `source "${KA_LIB:?run via ./lab}/k8s.sh"` (or `checks.sh`) |
| `KA_STATE` | private scratch folder for this challenge (backups, markers) |
| `CHALLENGE_DIR` | the challenge folder (for bundled files) |

Helpers from `lib/k8s.sh`:

| Helper | Does |
|---|---|
| `ensure_ns <ns>` | create namespace if missing |
| `wait_deploy <ns> <name> [timeout]` | wait for a rollout |
| `ka_worker` / `ka_controlplane` | node names (don't hard-code `node01`) |
| `ka_node_ip <node>` | InternalIP of a node |
| `on_node <node> '<cmd>'` | run as root on a node (local or over ssh) |
| `as_root <cmd...>` | run as root on this machine |
| `api_up` / `wait_api [secs]` | API server health |
| `node_ready <node> [secs]` | wait for a node to be Ready |
| `default_storageclass` | name of the default StorageClass |
| `ensure_metrics_server` / `release_metrics_server` | install only if missing; remove only if we installed it |

Assertions from `lib/checks.sh` (validate.sh and guided step checks):

```bash
check       "Deployment exists"            kubectl -n ns get deploy web
check_eq    "Has 3 replicas"   3           jp deploy/web ns '{.spec.replicas}'
check_match "Image is nginx"   '^nginx:'   jp deploy/web ns '{.spec.template.spec.containers[0].image}'
check_sh    "All pods Running" '[[ -z "$(kubectl -n "$NS" get pods --no-headers | grep -v Running)" ]]'
checks_done                                # always last
```

> [!IMPORTANT]
> **Every `check_*` must fail on the untouched starting state.** If a check is already true right
> after `setup.sh` (an unchanged image, a policy that isn't applied, replicas that are already
> running), someone who submits without doing anything gets points. Use a **guard** for those:
>
> ```bash
> guard    "Image unchanged"             kubectl ...       # constraint, already true at the start
> guard_eq "Still 2 replicas"   2        jp deploy/web ns '{.spec.replicas}'
> guard_sh "Policy A not applied" '! kubectl -n ns get netpol a'
> ```
>
> Guards never earn points until at least one real check passes, but breaking one still costs
> points. Verify on a cluster with **`lab selftest <id>`**: it sets up the challenge, validates it
> untouched and expects 0 passes.

`check_sh` snippets run in the validator's own shell, so your variables (like `$NS`) and the
helpers work inside them. `to_millicores` and `to_mebibytes` convert resource quantities.

### ⚖️ Rules that keep exam mode fair

1. **Unique names.** Each challenge uses its own namespace(s). Never `default`.
2. **Idempotent setup.** Re-running `setup.sh` must work (`kubectl apply`, `--dry-run=client -o yaml | kubectl apply -f -`).
3. **Pinned, small images.** `nginx:1.27-alpine`, `busybox:1.36`, `httpd:2.4-alpine` — never `:latest`.
4. **Setup waits** for what the candidate needs to see (`wait_deploy`), but not for things that are meant to fail.
5. **Untouched = 0 points.** Every `check_*` fails right after setup; constraints are `guard`s. `lab selftest <id>` proves it.
6. **One check per requirement.** Partial credit = passed checks ÷ total checks. Check the *outcome*
   (Pods Ready, curl works) as well as the *spec*, and accept every valid solution — e.g. a native
   sidecar *or* a regular second container, `kubectl patch` *or* `edit`.
7. **Validators never change the cluster** (read-only; temporary test Pods are OK if deleted).
8. **cleanup.sh removes everything**, including cluster-scoped objects, node labels/taints and files
   written to `$HOME` or `/etc`. Undo exactly what setup changed — restore backups from `$KA_STATE`.
9. **Disruptive challenges** back up what they break into `$KA_STATE` and ship `restore.sh`, which
   repairs the cluster only if it's still broken and then `wait_api`s. The grader runs it right after
   grading that question so the other questions can still be graded.
10. Use `{{WORKER}}` and `{{CONTROLPLANE}}` in markdown instead of node names.

### 📝 Writing task.md

Write it like an exam: context in one or two sentences, then numbered, precise requirements with
**exact names and values**. Don't explain how. Point at the docs section if useful.

### ✅ Writing solution.md

Commands first, then a short **Why** paragraph, then a docs link. Show the fastest exam-friendly
approach (imperative commands + `--dry-run=client -o yaml`) where possible.

## 🧭 Guided challenge layout

```
challenges/guided/probes-liveness-readiness/
├── challenge.conf        TYPE=guided, EXAM=false
├── intro.md              why the practice matters (shown once)
├── setup.sh / cleanup.sh
└── steps/
    ├── 01-readiness.md         instructions … <!-- solution --> answer
    ├── 01-readiness.check.sh   checks for this step
    ├── 01-readiness.solve.sh   reference answer for this step (selftest --solve)
    ├── 02-liveness.md
    └── 02-liveness.check.sh
```

`lab check` runs the current step's check; when it passes the next step is shown. Everything
after the `<!-- solution -->` line in a step is hidden until `lab solution`. Each step should teach
one idea and explain *why* in a sentence or two.

## 🧪 Testing your challenge

On a Killercoda CKA playground (or any kubeadm cluster):

```bash
lab selftest <id>          # untouched: must score 0
lab selftest --solve <id>  # with solve.sh: must score 100%
lab start <id>      # setup works and task renders?
lab check           # fails before you solve it?
# ... solve it ...
lab check           # passes after?
lab cleanup         # cluster back to normal? (kubectl get ns, nodes, taints)
lab start <id>      # setup works a second time?
```

Then run it inside an exam: `lab exam --track community --count 1`.
