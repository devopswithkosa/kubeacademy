# Wait for the dependency in an init container

Look at the current state:

```bash
kubectl -n init-lab get pods                 # CrashLoopBackOff
kubectl -n init-lab logs deploy/app          # db unreachable - exiting
```

Add an init container `wait-for-db` (image `busybox:1.36`) that loops until `http://db`
answers:

```bash
kubectl -n init-lab edit deployment app
kubectl -n init-lab get pods -w              # new Pod: Init:0/1
kubectl -n init-lab logs deploy/app -c wait-for-db
```

The new Pod waits patiently in `Init:0/1` instead of crash-looping, and its init logs say
exactly what it's waiting for. (The old crashing Pod stays until the new one is Ready —
that's the rolling update protecting you.)

When a Pod shows `Init:0/1`, run `lab check`.

<!-- solution -->
```yaml
    spec:
      initContainers:
      - name: wait-for-db
        image: busybox:1.36
        command: ["sh", "-c", "until wget -q -T 2 -O /dev/null http://db; do echo waiting for db; sleep 2; done"]
      containers:
      - name: app
        ...
```

Or as a patch:

```bash
kubectl -n init-lab patch deployment app -p '{"spec":{"template":{"spec":{"initContainers":[{"name":"wait-for-db","image":"busybox:1.36","command":["sh","-c","until wget -q -T 2 -O /dev/null http://db; do echo waiting for db; sleep 2; done"]}]}}}}'
```
