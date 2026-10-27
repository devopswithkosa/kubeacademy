# 🚀 Getting started on Killercoda (free)

Killercoda gives you a real two-node kubeadm cluster in the browser for free, for one hour per
session. That's enough for one full exam (50 min) or several practice challenges.

## 1️⃣ 1. Open a playground

Go to **https://killercoda.com/playgrounds/scenario/cka** and click **Start**. You get a terminal
on `controlplane` as `root`, with `node01` as the worker.

> [!TIP]
> The session timer is in the top bar. Start an exam only when **60+ minutes** remain.

## 2️⃣ 2. Clone and install

```bash
git clone https://github.com/devopswithkosa/kubeacademy.git ~/kubeacademy
cd ~/kubeacademy
./lab install          # puts `lab` on your PATH + enables the prompt timer
source ~/.bashrc
lab doctor             # checks the cluster, nodes, ssh to node01, tools
```

## 3️⃣ 3. Pick a mode

```bash
lab exam               # 8-9 random questions, 50 minutes, auto-graded
lab list               # browse everything
lab start hpa-autoscale            # practise one task, no timer
lab start probes-liveness-readiness  # guided best-practice lab
```

## 🖥️ Using your own cluster instead

Anything kubeadm-based with one control plane and at least one worker works best (the node-level
challenges ssh from the control plane to the worker as root). Requirements:

- bash 4+, `kubectl` pointed at the cluster, `curl`, `openssl`, `timeout`
- run on the control plane node for control-plane challenges (etcd/API server/kubelet)
- `helm` for the Helm challenges (they're skipped automatically if it's missing)

kind/minikube work for most `workloads`/`networking` challenges; node-level ones will fail there.

## 🧹 Resetting

```bash
lab cleanup            # after practice
lab reset              # after an exam
```

> [!NOTE]
> If something is really broken, start a fresh Killercoda session. It's free.
