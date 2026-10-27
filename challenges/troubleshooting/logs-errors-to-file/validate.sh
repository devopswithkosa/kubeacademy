#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

expected() {  # from the live log; the copy saved at setup if the log is unavailable
  local out
  out=$(kubectl -n "$NS" logs "$POD" -c "$CONTAINER" 2>/dev/null | grep -F -- "$MARKER")
  [[ -n "$out" ]] || out=$(cat "$KA_STATE/expected" 2>/dev/null)
  printf '%s' "$out"
}

check_sh "$FILE contains exactly the $MARKER lines of container $CONTAINER" '
  want=$(expected); got=$(cat "$FILE" 2>/dev/null)
  [[ -n "$want" && "$got" == "$want" ]]
'
guard_eq "Pod $POD is still Running"  Running  jp "pod/$POD" "$NS" '{.status.phase}'

checks_done
