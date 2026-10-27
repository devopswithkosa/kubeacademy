# Task

The `{{APP}}` Deployment in the `{{NS}}` namespace has to scale with load.

Create a HorizontalPodAutoscaler named `{{HPA}}` in the `{{NS}}` namespace that:

1. Targets the existing Deployment `{{APP}}`
2. Aims for **{{CPU_PCT}}%** average CPU utilisation per Pod
3. Runs a minimum of **{{MIN_REPLICAS}}** and a maximum of **{{MAX_REPLICAS}}** Pods
4. Uses a scale-down stabilization window of **{{WINDOW}} seconds**

Docs: Tasks → Run Applications → HorizontalPodAutoscaler Walkthrough
