#!/usr/bin/env bash
# Assertion helpers for validate.sh and guided step checks.
#
#   check      "description" <command...>          pass when the command exits 0
#   check_sh   "description" '<bash snippet>'      pass when the snippet exits 0
#   check_eq   "description" <expected> <command...>   pass when stdout == expected
#   check_match "description" <regex> <command...>     pass when stdout matches regex
#   jp <resource> <namespace|""> '<jsonpath>'      print a jsonpath value
#   guard / guard_eq / guard_sh                    constraints ("don't change X"); see below
#   checks_done                                    print summary and exit
#
# Rule: every check_* must FAIL on the untouched starting state. Anything that is already
# true at the start (unchanged image, policy not applied, ...) is a guard, not a check.
#
# When KA_RESULT_FILE is set, every result is also appended to it as "PASS|FAIL<TAB>description".

source "${KA_LIB:?run via ./lab}/k8s.sh"

_KA_PASS=0
_KA_FAIL=0

# Keep a hung API server from stalling the grader. Commands that watch or stream
# have their own --timeout, and a request timeout would cut them off early.
kubectl() {
  case "${1:-}" in
    wait|rollout|exec|logs|run|debug|attach|port-forward) command kubectl "$@" ;;
    *) command kubectl --request-timeout=15s "$@" ;;
  esac
}

_ka_record() {
  local status="$1" desc="$2" detail="${3:-}"
  if [[ "$status" == PASS ]]; then
    _KA_PASS=$(( _KA_PASS + 1 ))
    printf '  %s✔%s %s\n' "${C_GREEN:-}" "${C_RESET:-}" "$desc"
  else
    _KA_FAIL=$(( _KA_FAIL + 1 ))
    printf '  %s✘%s %s%s\n' "${C_RED:-}" "${C_RESET:-}" "$desc" "${detail:+ ${C_DIM:-}($detail)${C_RESET:-}}"
  fi
  if [[ -n "${KA_RESULT_FILE:-}" ]]; then
    printf '%s\t%s\n' "$status" "$desc" >> "$KA_RESULT_FILE"
  fi
}

check() {
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then _ka_record PASS "$desc"; else _ka_record FAIL "$desc"; fi
}

check_sh() {
  local desc="$1" snippet="$2"
  if ( eval "$snippet" ) >/dev/null 2>&1; then _ka_record PASS "$desc"; else _ka_record FAIL "$desc"; fi
}

check_eq() {
  local desc="$1" expected="$2"; shift 2
  local actual
  actual="$("$@" 2>/dev/null)"
  if [[ "$actual" == "$expected" ]]; then
    _ka_record PASS "$desc"
  else
    _ka_record FAIL "$desc" "expected '$expected', got '${actual:-<empty>}'"
  fi
}

check_match() {
  local desc="$1" regex="$2"; shift 2
  local actual
  actual="$("$@" 2>/dev/null)"
  if [[ "$actual" =~ $regex ]]; then
    _ka_record PASS "$desc"
  else
    _ka_record FAIL "$desc" "got '${actual:0:60}'"
  fi
}

jp() {
  local res="$1" ns="$2" path="$3"
  if [[ -n "$ns" ]]; then
    kubectl get "$res" -n "$ns" -o jsonpath="$path" 2>/dev/null
  else
    kubectl get "$res" -o jsonpath="$path" 2>/dev/null
  fi
}

# Convert a CPU quantity to millicores: 500m -> 500, 1 -> 1000, 0.5 -> 500.
to_millicores() {
  local q="$1"
  if [[ "$q" == *m ]]; then echo "${q%m}"
  elif [[ -z "$q" ]]; then echo 0
  else awk -v v="$q" 'BEGIN { printf "%d", v * 1000 }'
  fi
}

# Convert a memory quantity to MiB: 512Mi -> 512, 1Gi -> 1024, 1048576Ki -> 1024.
to_mebibytes() {
  local q="$1"
  case "$q" in
    *Ki) echo $(( ${q%Ki} / 1024 )) ;;
    *Mi) echo "${q%Mi}" ;;
    *Gi) echo $(( ${q%Gi} * 1024 )) ;;
    *K|*k) echo $(( ${q%[Kk]} * 1000 / 1048576 )) ;;
    *M) echo $(( ${q%M} * 1000000 / 1048576 )) ;;
    *G) echo $(( ${q%G} * 1000000000 / 1048576 )) ;;
    "") echo 0 ;;
    *) echo $(( q / 1048576 )) ;;
  esac
}

# Guards are constraints ("image unchanged", "policy A not applied"). They are true in the
# starting state, so they must not earn points on their own: until at least one real check
# passes, every guard counts as failed. Once there's progress they count normally, so
# breaking a constraint still costs points.
_KA_GUARD_DESC=()
_KA_GUARD_OK=()
_KA_GUARD_DETAIL=()

_ka_guard() {
  _KA_GUARD_DESC+=("$1"); _KA_GUARD_OK+=("$2"); _KA_GUARD_DETAIL+=("${3:-}")
}

guard() {
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then _ka_guard "$desc" 1; else _ka_guard "$desc" 0; fi
}

guard_sh() {
  local desc="$1" snippet="$2"
  if ( eval "$snippet" ) >/dev/null 2>&1; then _ka_guard "$desc" 1; else _ka_guard "$desc" 0; fi
}

guard_eq() {
  local desc="$1" expected="$2"; shift 2
  local actual
  actual="$("$@" 2>/dev/null)"
  if [[ "$actual" == "$expected" ]]; then _ka_guard "$desc" 1
  else _ka_guard "$desc" 0 "expected '$expected', got '${actual:-<empty>}'"; fi
}

_ka_resolve_guards() {
  local i progress=$_KA_PASS
  for i in "${!_KA_GUARD_DESC[@]}"; do
    if (( progress == 0 )); then
      _ka_record FAIL "${_KA_GUARD_DESC[$i]}" "no task requirement met yet"
    elif [[ "${_KA_GUARD_OK[$i]}" == 1 ]]; then
      _ka_record PASS "${_KA_GUARD_DESC[$i]}"
    else
      _ka_record FAIL "${_KA_GUARD_DESC[$i]}" "${_KA_GUARD_DETAIL[$i]}"
    fi
  done
}

checks_done() {
  _ka_resolve_guards
  local total=$(( _KA_PASS + _KA_FAIL ))
  echo
  if (( _KA_FAIL == 0 )); then
    printf '  %sAll %d checks passed%s\n' "${C_GREEN:-}" "$total" "${C_RESET:-}"
    exit 0
  fi
  printf '  %s%d/%d checks passed%s\n' "${C_YELLOW:-}" "$_KA_PASS" "$total" "${C_RESET:-}"
  exit 1
}
