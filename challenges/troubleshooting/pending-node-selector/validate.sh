#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

WORKER=$(ka_worker)

guard_eq "Deployment nodeSelector is unchanged ($LABEL_KEY=$LABEL_VALUE)" "{\"$LABEL_KEY\":\"$LABEL_VALUE\"}" \
  jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.nodeSelector}'
guard_sh "Deployment has no added affinity or tolerations" '
  [[ -z "$(jp "deploy/$DEPLOY" "$NS" "{.spec.template.spec.affinity}{.spec.template.spec.tolerations}")" ]]
'
guard_eq "Deployment still wants 2 replicas"    2  jp "deploy/$DEPLOY" "$NS" '{.spec.replicas}'
check_eq "Node $WORKER is labelled $LABEL_KEY=$LABEL_VALUE" "$LABEL_VALUE" \
  jp "node/$WORKER" "" "{.metadata.labels.$LABEL_KEY}"
check    "Rollout completes"                        wait_deploy "$NS" "$DEPLOY" 90s
check_eq "2 replicas are available"             2  jp "deploy/$DEPLOY" "$NS" '{.status.availableReplicas}'
check_sh "All $DEPLOY Pods run on $WORKER" '
  nodes=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" --field-selector=status.phase=Running \
    -o jsonpath="{range .items[*]}{.spec.nodeName}{\"\n\"}{end}")
  [[ $(grep -c . <<<"$nodes") -ge 2 ]] && [[ -z "$(grep -vx "$WORKER" <<<"$nodes")" ]]
'

checks_done
