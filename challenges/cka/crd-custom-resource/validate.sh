#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CR="backups.ops.kubeacademy.io/$NAME"

file_lists_all() {
  as_root test -s "$OUTFILE" || return 1
  local want
  for want in "$NAME" legacy-weekly archive-monthly "$NS" "$OTHER_NS"; do
    as_root grep -qF -- "$want" "$OUTFILE" || return 1
  done
}

check    "Backup '$NAME' exists in '$NS'"          kubectl -n "$NS" get "$CR"
check_eq "spec.schedule is '$SCHEDULE'"            "$SCHEDULE"   jp "$CR" "$NS" '{.spec.schedule}'
check_eq "spec.retention is $RETENTION"            "$RETENTION"  jp "$CR" "$NS" '{.spec.retention}'
check    "$OUTFILE lists every Backup in every namespace (incl. '$NAME')"  file_lists_all

guard    "CRD backups.ops.kubeacademy.io is still installed"   kubectl get crd backups.ops.kubeacademy.io
guard    "The existing Backup 'legacy-weekly' was not deleted"  kubectl -n "$NS" get backups.ops.kubeacademy.io legacy-weekly

checks_done
