# Why this matters

Containers in a Pod do **not** share a filesystem — each has its own image layers. When a sidecar
must hand files to the main container (generated config, fetched content, log files for a
shipper), the standard tool is an **`emptyDir`** volume:

- created empty when the Pod is scheduled to a node, mounted into any containers that list it
- survives **container** restarts, but is deleted with the **Pod** — it is scratch space, never
  a place for data you need to keep
- `medium: Memory` puts it on **tmpfs** (RAM): fast, but it counts against the Pod's memory, so
  always pair it with a **`sizeLimit`**

Everything in this lab happens in the empty `emptydir-lab` namespace.
