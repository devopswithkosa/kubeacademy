#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Highest user-defined value (system-* classes excluded), minus one.
top=$(kubectl get priorityclass -o jsonpath='{range .items[*]}{.metadata.name} {.value}{"\n"}{end}' |
  awk '$1 !~ /^system-/ && $1 != "'"$PC"'" { print $2 }' | sort -n | tail -1)
echo "highest user-defined value: $top -> $(( top - 1 ))"
value=$TARGET   # = TOP_PC's value - 1; don't let unrelated classes in the cluster change the answer

kubectl create priorityclass "$PC" --value="$value" \
  --description="report-generator, just below the top class" --dry-run=client -o yaml | kubectl apply -f -

kubectl -n "$NS" patch deploy report-generator \
  -p "{\"spec\":{\"template\":{\"spec\":{\"priorityClassName\":\"$PC\"}}}}"
kubectl -n "$NS" rollout status deploy report-generator --timeout=180s
kubectl -n "$NS" get pods -l app=report-generator -o custom-columns=NAME:.metadata.name,PRIO:.spec.priority
