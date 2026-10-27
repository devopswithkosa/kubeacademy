#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

OUT="$HOME/$OUT_FILE"

check_match "Helm repo 'argocd' points at argoproj.github.io/argo-helm" '^https://argoproj\.github\.io/argo-helm/?$' \
  bash -c "helm repo list 2>/dev/null | awk '\$1 == \"argocd\" { print \$2 }'"
check    "Namespace '$NS' exists"                 kubectl get namespace "$NS"
check    "~/$OUT_FILE exists and is not empty" test -s "$OUT"
check_sh "Manifest contains no CustomResourceDefinition" '
  [[ -s "$OUT" ]] && ! grep -Eq "^kind:[[:space:]]*\"?CustomResourceDefinition" "$OUT"
'
check_sh "Manifest contains the argocd-server Deployment" '
  awk "/^---/ { if (d && s) f = 1; d = 0; s = 0; next }
       /^kind:[[:space:]]*Deployment[[:space:]]*\$/ { d = 1 }
       /^  name:[[:space:]]*\"?[a-z0-9-]*argocd-server\"?[[:space:]]*\$/ { s = 1 }
       END { if (d && s) f = 1; exit !f }" "$OUT"
'
check_sh "Rendered for namespace '$NS'" '
  grep -Eq "^[[:space:]]+namespace:[[:space:]]*\"?$NS\"?[[:space:]]*$" "$OUT" &&
  ! grep -Eq "^[[:space:]]+namespace:[[:space:]]*\"?default\"?[[:space:]]*$" "$OUT"
'
check    "Rendered from chart argo-cd 7.7.3"          grep -q "argo-cd-7\.7\.3" "$OUT"

checks_done
