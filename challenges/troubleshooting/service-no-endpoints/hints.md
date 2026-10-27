`kubectl -n {{NS}} get endpointslices` — does the Service have any endpoints at all?
---
Compare the Service's selector with `kubectl -n {{NS}} get pods --show-labels`. Then check which port nginx listens on.
---
There are two mistakes in the Service: the selector (`app={{BAD_APP}}`) and the `targetPort` ({{BAD_PORT}} instead of 80).
