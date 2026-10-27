#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

P="pdb/$PDB"
if [[ "$PDB_FIELD" == minAvailable ]]; then OTHER=maxUnavailable; else OTHER=minAvailable; fi

# Give the disruption controller a moment to publish status for a just-created PDB.
for _ in 1 2 3 4 5; do
  [[ -n "$(jp "$P" "$NS" '{.status.observedGeneration}')" &&
     "$(jp "$P" "$NS" '{.status.observedGeneration}')" == "$(jp "$P" "$NS" '{.metadata.generation}')" ]] && break
  kubectl -n "$NS" get "$P" >/dev/null 2>&1 || break
  sleep 2
done

check    "PodDisruptionBudget $PDB exists in $NS"  kubectl -n "$NS" get "$P"
check_sh "Uses $PDB_FIELD: $PDB_VALUE and no $OTHER" '
  [[ "$(jp "$P" "$NS" "{.spec.$PDB_FIELD}")" == "$PDB_VALUE" && -z "$(jp "$P" "$NS" "{.spec.$OTHER}")" ]]
'
# expectedPods counts the Pods the selector matches: $REPLICAS for the target alone,
# $((REPLICAS + 1)) if the decoy is included as well.
check_eq "Selector matches exactly the $REPLICAS Pods of $APP (status.expectedPods)" "$REPLICAS" \
  jp "$P" "$NS" '{.status.expectedPods}'
check_sh "All $REPLICAS Pods healthy and exactly 1 disruption allowed" '
  [[ "$(jp "$P" "$NS" "{.status.currentHealthy}/{.status.disruptionsAllowed}")" == "$REPLICAS/1" ]]
'
guard_eq "Deployment $APP still has $REPLICAS replicas" "$REPLICAS" jp "deploy/$APP" "$NS" '{.spec.replicas}'
guard_eq "Deployment metrics-exporter still has 1 replica" 1 jp deploy/metrics-exporter "$NS" '{.spec.replicas}'

checks_done
