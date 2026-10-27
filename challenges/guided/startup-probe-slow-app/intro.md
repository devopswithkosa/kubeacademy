# Why this matters

Some apps need a long time before they can answer health checks: JVMs warming up, caches being
loaded, migrations running. A **liveness probe** that starts checking immediately will kill
such an app before it ever finishes booting — and it will keep doing so forever.

The old workaround was a huge `initialDelaySeconds` on the liveness probe. That delays
detection of a *real* hang on every restart too, and it has to be tuned for the slowest boot
you'll ever see. A **startupProbe** is the right tool: liveness and readiness are switched off
until the startup probe succeeds once, so you get a generous boot budget *and* a fast,
strict liveness probe afterwards.

Everything in this lab happens in the `startup-lab` namespace. The Deployment `slow` runs nginx
behind a 30-second "boot" (`sleep 30`), with a liveness probe that gives up after ~15 seconds.
