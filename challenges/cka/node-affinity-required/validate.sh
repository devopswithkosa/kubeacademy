#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

WORKER=$(ka_worker)
CP=$(ka_controlplane)
D="deploy/$APP"
LABELLED=$(kubectl get nodes -l "$LABEL_KEY=$LABEL_VAL" -o name 2>/dev/null)
# key|operator|values for every required matchExpression in the Pod template
EXPRS=$(jp "$D" "$NS" '{range .spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[*].matchExpressions[*]}{.key}|{.operator}|{.values[*]}{"\n"}{end}')

check_sh "Node $WORKER is labelled $LABEL_KEY=$LABEL_VAL" '
  grep -qx "node/$WORKER" <<<"$LABELLED"
'
check_sh "Deployment requires $LABEL_KEY=$LABEL_VAL via requiredDuringSchedulingIgnoredDuringExecution" '
  awk -F"|" -v k="$LABEL_KEY" -v v="$LABEL_VAL" "
    \$1 == k && \$2 == \"In\" { n = split(\$3, a, \" \"); for (i = 1; i <= n; i++) if (a[i] == v) ok = 1 }
    \$1 == k && \$2 == \"Exists\" { ok = 1 }
    END { exit !ok }" <<<"$EXPRS"
'
check_sh "All $REPLICAS Pods carry the affinity and are Ready on $WORKER" '
  command kubectl -n "$NS" rollout status "$D" --timeout=90s >/dev/null 2>&1
  pods=$(kubectl -n "$NS" get pods -l "app=$APP" -o jsonpath="{range .items[*]}{.metadata.deletionTimestamp}|{.spec.nodeName}|{.status.conditions[?(@.type==\"Ready\")].status}|{.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[*].matchExpressions[*].key}{\"\\n\"}{end}")
  awk -F"|" -v w="$WORKER" -v k="$LABEL_KEY" -v want="$REPLICAS" "
    NF && \$1 == \"\" { total++; if (\$2 == w && \$3 == \"True\" && (\" \" \$4 \" \") ~ (\" \" k \" \")) good++ }
    END { exit !(total == want && good == want) }" <<<"$pods"
'
guard_sh "No other node carries $LABEL_KEY=$LABEL_VAL" '
  [[ -z "$(grep -vx "node/$WORKER" <<<"$LABELLED" | grep .)" ]]
'
guard_sh "No nodeSelector or nodeName in the Pod template" '
  [[ -z "$(jp "$D" "$NS" "{.spec.template.spec.nodeSelector}{.spec.template.spec.nodeName}")" ]]
'
guard_eq "Replicas still $REPLICAS" "$REPLICAS" jp "$D" "$NS" '{.spec.replicas}'

checks_done
