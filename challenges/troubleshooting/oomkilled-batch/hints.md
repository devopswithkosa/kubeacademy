`kubectl -n {{NS}} describe pod <pod>` — look at **Last State** and its **Reason** and exit code.
---
Exit code 137 / `OOMKilled` means the container went over its memory **limit**. Compare the limit with what each batch needs.
---
`kubectl -n {{NS}} set resources deployment {{DEPLOY}} --limits=memory={{MIN_LIMIT}}`
