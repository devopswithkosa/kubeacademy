# Task

A Helm chart for the team's web frontend is in **`~/charts/{{CHART}}`** (it deploys
`nginx:{{OLD_TAG}}` by default).

1. Install the chart as release **`{{RELEASE}}`** into the namespace **`{{NS}}`**, which must be
   created by the same command, with these values:
   - `replicaCount`: **{{REPLICAS}}**
   - `service.type`: **NodePort**
2. Then **upgrade** the release so the Pods run the image tag **`{{NEW_TAG}}`** (value `image.tag`).
   Keep `replicaCount` and `service.type` from step 1.
3. The release must be at **revision 2** with status **deployed**, and all {{REPLICAS}} Pods Ready.

Don't edit the files in the chart.

Docs: https://helm.sh/docs/helm/helm_install/ and https://helm.sh/docs/helm/helm_upgrade/
