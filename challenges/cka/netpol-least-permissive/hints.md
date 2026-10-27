Read each file's `spec.ingress[].from` carefully. Two selectors in the **same** list item are combined with AND; two separate list items (each starting with `-`) are combined with OR.
---
An `ingress: [{}]` rule allows everything. An `ipBlock` widens access to anything with an address in that range, Pod or not.
---
Check the labels first: `kubectl -n {{WEB_NS}} get pods --show-labels` and `kubectl get ns {{WEB_NS}} --show-labels`. Then `kubectl apply -f` the one file you chose.
