#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Remember what already existed so cleanup only removes what this task created.
if helm repo list 2>/dev/null | awk 'NR > 1 { print $1 }' | grep -qx argocd; then
  touch "$KA_STATE/repo-existed"
fi
if kubectl get crd applications.argoproj.io >/dev/null 2>&1; then
  touch "$KA_STATE/crds-existed"
fi
rm -f "$HOME/$OUT_FILE"
echo "nothing to prepare — helm $(helm version --short 2>/dev/null) is ready"
