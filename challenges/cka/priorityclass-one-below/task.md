# Task

The `report-generator` Deployment in the `{{NS}}` namespace keeps getting preempted. The
cluster already has some **user-defined** PriorityClasses (ignore the built-in `system-*` ones).

1. Create a PriorityClass named `{{PC}}` whose value is **exactly one less** than the
   highest existing user-defined PriorityClass. It must **not** be the global default.
2. Patch the existing Deployment `report-generator` in the `{{NS}}` namespace to use the
   `{{PC}}` PriorityClass.
3. The Deployment's Pods must be Running with the new priority.

Docs: Concepts → Scheduling, Preemption and Eviction → Pod Priority and Preemption
