#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

answer() {  # the file's non-empty lines, trimmed
  [[ -f "$FILE" ]] || return 1
  grep -v '^[[:space:]]*$' "$FILE" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

check_eq "$FILE contains only the name of the top-CPU Pod with app=$SEL_APP"  "$BURNER"  answer
guard_eq "The 3 app=$SEL_APP Pods were not deleted"  3 \
  bash -c "kubectl -n '$NS' get pods -l app='$SEL_APP' --no-headers 2>/dev/null | grep -c Running"

checks_done
