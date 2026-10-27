`kubectl -n {{NS}} logs deploy/{{RUNNER}}` — the error says *who* is calling and *what* is denied.
---
`kubectl auth can-i list {{RESOURCE}} -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}` lets you test permissions as the ServiceAccount.
---
`kubectl -n {{NS}} create role {{ROLE}} --verb=get,list,watch --resource={{RESOURCE}}`, then `kubectl -n {{NS}} create rolebinding {{BINDING}} --role={{ROLE}} --serviceaccount={{NS}}:{{SA}}`.
