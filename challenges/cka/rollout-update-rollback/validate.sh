#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

D="deploy/$APP"
REV=$(jp "$D" "$NS" '{.metadata.annotations.deployment\.kubernetes\.io/revision}')
[[ "$REV" =~ ^[0-9]+$ ]] || REV=0
IMG=$(jp "$D" "$NS" '{.spec.template.spec.containers[0].image}')
# revision|image|change-cause for every ReplicaSet of the Deployment
RS=$(kubectl -n "$NS" get rs -l "app=$APP" -o jsonpath='{range .items[*]}{.metadata.annotations.deployment\.kubernetes\.io/revision}|{.spec.template.spec.containers[0].image}|{.metadata.annotations.kubernetes\.io/change-cause}{"\n"}{end}' 2>/dev/null)

new_img_re="(^|/)nginx:${NEW_TAG//./\\.}\$"
old_img_re="(^|/)nginx:${OLD_TAG//./\\.}\$"

check_sh "The Deployment was updated to nginx:$NEW_TAG (a ReplicaSet with that image exists)" '
  awk -F"|" -v re="$new_img_re" "\$2 ~ re { found=1 } END { exit !found }" <<<"$RS"
'
check_sh "The nginx:$NEW_TAG revision records change-cause '$CAUSE'" '
  awk -F"|" -v re="$new_img_re" -v c="$CAUSE" "\$2 ~ re && \$3 == c { found=1 } END { exit !found }" <<<"$RS"
'
check_sh "Rolled back: template is nginx:$OLD_TAG again at revision >= 3" '
  [[ "$IMG" =~ $old_img_re ]] && (( REV >= 3 ))
'
check_sh "The rollback has finished and all replicas are Ready" '
  (( REV >= 3 )) &&
  command kubectl -n "$NS" rollout status "$D" --timeout=60s &&
  [[ "$(jp "$D" "$NS" "{.status.updatedReplicas}/{.status.readyReplicas}")" == "$(jp "$D" "$NS" "{.spec.replicas}/{.spec.replicas}")" ]]
'
check_sh "$HISTORY_FILE holds the rollout history taken after the rollback" '
  f="$HISTORY_FILE"
  (( REV >= 3 )) && [[ -s "$f" ]] &&
  grep -q "REVISION" "$f" &&
  grep -qF -- "$CAUSE" "$f" &&
  grep -Eq "^$REV[[:space:]]" "$f"
'
guard_eq "Replicas unchanged (2)" 2 jp "$D" "$NS" '{.spec.replicas}'

checks_done
