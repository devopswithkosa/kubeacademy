# 🛠️ Practice mode

Work through any challenge at your own pace: no timer, check as often as you like.

```bash
lab list                       # everything, grouped by track
lab list --track troubleshooting
lab list --tag networkpolicy
lab info netpol-least-permissive
```

## 🧩 Task challenges (cka, troubleshooting, community)

```bash
lab start crashloop-missing-config   # or the number from `lab list`
lab task        # show the task again
lab check       # run the validator — every check shows ✔ / ✘
lab hint        # one hint at a time (run again for the next)
lab solution    # full worked answer + why
lab cleanup     # remove everything the challenge created
```

> [!WARNING]
> Only one practice challenge is active at a time. Run `lab cleanup` before starting another.

## 🧭 Guided labs

Guided labs teach a best practice in small steps. Each step explains *why*, tells you what to do,
and is checked before you move on.

```bash
lab start probes-liveness-readiness
lab check       # checks the current step; on success shows the next one
lab solution    # answer for the current step only
lab step 3      # jump to a step
lab cleanup
```

## 🗓️ Suggested study path

1. **Week 1 — foundations:** the `guided` workloads labs (probes, resources, rollouts, config, secrets).
2. **Week 2 — security & networking:** guided security labs, network policies, Services, Ingress, Gateway API.
3. **Week 3 — CKA tasks:** every `cka` challenge in practice mode until each takes < its `MINUTES`.
4. **Week 4 — troubleshooting + exams:** `troubleshooting` track, then `lab exam` every day.
   Track your scores with `lab history`.
