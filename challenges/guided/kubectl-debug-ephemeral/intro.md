# Why this matters

Good production images are **minimal**: distroless or scratch-based, no shell, no `ps`, no
`curl`. That shrinks the attack surface — and makes `kubectl exec -- sh` useless when something
breaks. Don't "fix" that by adding debugging tools to your images. Use **`kubectl debug`**:

- **ephemeral containers** — temporarily add a tools container *into a running Pod*, sharing its
  network and (with `--target`) its process namespace, without restarting it
- **debug by copy** — clone the Pod with extra tools, leaving the original untouched
- **node debugging** — get a shell on a node through the API, without SSH

Everything in this lab happens in the `debug-lab` namespace. A Pod **`app`** is running a
single container **`app`** from `registry.k8s.io/pause:3.10` — a static binary with no shell at
all, standing in for your distroless app.
