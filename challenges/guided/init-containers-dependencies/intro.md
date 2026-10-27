# Why this matters

Apps often depend on something else being up first — a database, a cache, a config service.
Started in the wrong order, they crash, restart, back off, and fill dashboards with
`CrashLoopBackOff` noise that hides real problems.

An **init container** runs to completion *before* the app containers start. Use it to wait for
a dependency, run a migration or fetch config — logic you don't want baked into the app image.
While it runs the Pod shows `Init:0/1`, which tells you at a glance *what* the Pod is waiting
for.

Everything in this lab happens in the `init-lab` namespace. The Deployment `app` talks to a
service called `db` — which doesn't exist yet, so the app keeps crashing.
