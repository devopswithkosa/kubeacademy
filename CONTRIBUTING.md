# 🤝 Contributing

> [!TIP]
> New challenges are the most valuable contribution, especially troubleshooting scenarios you've
> hit in real life.

1. Fork and clone the repo.
2. `./lab new my-challenge --track community` (add `--guided` for a step-by-step lab).
3. Fill in the files — read [docs/WRITING-CHALLENGES.md](docs/WRITING-CHALLENGES.md) first.
4. Test on a fresh Killercoda CKA playground: `lab start`, `lab check` (fails), solve, `lab check`
   (passes), `lab cleanup`, then once more inside `lab exam --track community --count 1`.
5. `./lab lint` and `bash scripts/catalog.sh > docs/CATALOG.md`.
6. Open a pull request describing the scenario and how you tested it.

Good challenges:

- have one clear goal and exact names/values in the task
- grade the *outcome*, accept every valid solution, and give partial credit (several checks)
- clean up completely, including anything outside the namespace
- explain *why* in the solution — that's what people learn from

Bugs: open an issue with the challenge id, `lab doctor` output and the relevant log from
`~/.kubeacademy/exam/`.
