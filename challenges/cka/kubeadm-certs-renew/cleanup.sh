#!/usr/bin/env bash
# A renewed certificate is just a newer valid certificate, so it stays (there's nothing to undo).
source "${KA_LIB:?run via ./lab}/k8s.sh"

bash "$CHALLENGE_DIR/restore.sh"
as_root rm -f "${OUTFILE:?}"
rm -f "$KA_STATE/kube-apiserver.yaml" "$KA_STATE/apiserver.serial" "$KA_STATE/apiserver.enddate" \
  "$KA_STATE/kubelet-client.serial" "$KA_STATE/setup-time"
true
