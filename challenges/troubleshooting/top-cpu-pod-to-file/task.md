# Task

**Ticket #3318 — {{NS}} team:** "The nodes are running hot since the last batch release.
One of our `{{SEL_APP}}` workers seems to be stuck in a busy loop, but we can't tell which."

1. Among the Pods with the label **`app={{SEL_APP}}`** in namespace `{{NS}}`, find the Pod
   that currently uses the **most CPU**.
2. Write **only its name** (one line, nothing else) to **`{{FILE}}`**.
3. Don't delete or change any of the Pods.

> metrics-server is installed in the cluster.
