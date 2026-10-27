#!/usr/bin/env bash
# lab selftest: prove a challenge grades correctly on a real cluster.
#
#   default   set up, validate the UNTOUCHED state       -> every check must FAIL (score 0)
#   --solve   set up, run solve.sh, validate              -> every check must PASS (score 100)
#
# Guided labs: the default mode checks step 1; --solve runs each step's NN-*.solve.sh and then
# that step's check, in order.

selftest_usage() {
  cat <<EOF
Usage: lab selftest [--solve] [--track "cka troubleshooting"] [id ...]

  (default)   untouched challenges must score 0
  --solve     the reference solution (solve.sh) must score 100%

Takes ~1-2 min per challenge, so split big runs across sessions:

  lab selftest                         # exam challenges, untouched
  lab selftest --solve                 # exam challenges, solved
  lab selftest --track guided          # guided labs, untouched (step 1)
  lab selftest --solve --track guided  # guided labs, every step solved
  lab selftest --solve hpa-autoscale   # just one
EOF
}

cmd_selftest() {
  local tracks="cka troubleshooting community" mode=untouched dir
  local -a ids=() dirs=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --track|--tracks) tracks="$2"; shift 2 ;;
      --solve) mode=solve; shift ;;
      -h|--help) selftest_usage; return 0 ;;
      *) ids+=("$1"); shift ;;
    esac
  done
  exam_active && die "an exam is in progress — 'lab reset' first"
  practice_load
  [[ -z "$P_ID" ]] || die "'$P_ID' is set up — 'lab cleanup' first"
  api_up || die "cannot reach the Kubernetes API"

  if (( ${#ids[@]} > 0 )); then
    for dir in "${ids[@]}"; do
      dirs+=("$(challenge_dir "$dir" || die "unknown challenge: $dir")")
    done
  else
    while read -r dir; do
      load_challenge "$dir"
      [[ " $tracks " == *" $C_TRACK "* ]] || continue
      if [[ "$TYPE" == guided || "$EXAM" == true ]]; then dirs+=("$dir"); fi
    done < <(challenge_dirs)
  fi

  local log_dir="$KA_HOME/selftest"
  rm -rf "$log_dir"; mkdir -p "$log_dir"
  if [[ "$mode" == solve ]]; then
    header "Self-test (solved): ${#dirs[@]} challenges — every check should PASS"
  else
    header "Self-test (untouched): ${#dirs[@]} challenges — every check should FAIL"
  fi

  SELFTEST_BAD=(); SELFTEST_BROKEN=()
  local n=0 missing
  for dir in "${dirs[@]}"; do
    n=$(( n + 1 ))
    load_challenge "$dir"
    printf '  [%2d/%d] %-36s ' "$n" "${#dirs[@]}" "$C_ID"
    missing=$(missing_requirements)
    if [[ -n "$missing" ]]; then echo "${C_DIM}skipped (needs $missing)${C_RESET}"; continue; fi

    if ! challenge_vars_generate "$dir"; then
      echo "${C_RED}vars.sh failed${C_RESET}"; SELFTEST_BROKEN+=("$C_ID: vars.sh failed"); continue
    fi
    if ! run_challenge_script "$dir" setup.sh > "$log_dir/$C_ID.setup.log" 2>&1; then
      echo "${C_RED}setup failed${C_RESET} ($log_dir/$C_ID.setup.log)"
      SELFTEST_BROKEN+=("$C_ID: setup failed")
    elif [[ "$mode" == solve ]]; then
      _selftest_solved "$dir" "$log_dir"
    else
      _selftest_untouched "$dir" "$log_dir"
    fi
    [[ -f "$dir/restore.sh" ]] && run_challenge_script "$dir" restore.sh >> "$log_dir/$C_ID.cleanup.log" 2>&1
    run_challenge_script "$dir" cleanup.sh >> "$log_dir/$C_ID.cleanup.log" 2>&1 ||
      SELFTEST_BROKEN+=("$C_ID: cleanup reported errors")
    rm -rf "${STATE_ROOT:?}/$C_ID"
  done

  echo
  if (( ${#SELFTEST_BAD[@]} == 0 && ${#SELFTEST_BROKEN[@]} == 0 )); then
    if [[ "$mode" == solve ]]; then ok "Every reference solution scores 100%."
    else ok "All challenges score 0 when untouched."; fi
    return 0
  fi
  if (( ${#SELFTEST_BAD[@]} )); then
    if [[ "$mode" == solve ]]; then err "${#SELFTEST_BAD[@]} check(s) FAIL with the reference solution:"
    else err "${#SELFTEST_BAD[@]} check(s) pass on the starting state:"; fi
    printf '    %s\n' "${SELFTEST_BAD[@]}"
  fi
  (( ${#SELFTEST_BROKEN[@]} )) && { err "${#SELFTEST_BROKEN[@]} problem(s):"; printf '    %s\n' "${SELFTEST_BROKEN[@]}"; }
  echo "  Logs: $log_dir"
  return 1
}

# _selftest_run_check <dir> <check-script> <result-file> <log>
_selftest_run_check() {
  : > "$3"
  KA_RESULT_FILE="$3" NO_COLOR=1 with_challenge_env "$1" timeout 300 bash "$2" >> "$4" 2>&1
}

_selftest_untouched() {
  local dir="$1" log_dir="$2" res validator passes s d
  res="$log_dir/$C_ID.tsv"
  validator="$dir/validate.sh"
  [[ "$TYPE" == guided ]] && validator=$(ls -1 "$dir"/steps/[0-9]*.check.sh 2>/dev/null | head -1)
  _selftest_run_check "$dir" "$validator" "$res" "$log_dir/$C_ID.validate.log"
  passes=$(grep -c '^PASS' "$res" || true)
  if [[ ! -s "$res" ]]; then
    echo "${C_RED}validator produced no results${C_RESET}"
    SELFTEST_BROKEN+=("$C_ID: validator produced no results ($log_dir/$C_ID.validate.log)")
  elif (( passes == 0 )); then
    echo "${C_GREEN}✔ 0/$(grep -c . "$res") pass untouched${C_RESET}"
  else
    echo "${C_RED}✘ $passes check(s) pass without solving${C_RESET}"
    while IFS=$'\t' read -r s d; do
      [[ "$s" == PASS ]] && { echo "           - $d"; SELFTEST_BAD+=("$C_ID: $d"); }
    done < "$res"
  fi
}

_selftest_solved() {
  local dir="$1" log_dir="$2" res s d fails total=0 failed=0 step check solve
  local log="$log_dir/$C_ID.solve.log"
  if [[ "$TYPE" == guided ]]; then
    for step in "$dir"/steps/[0-9]*.md; do
      check="${step%.md}.check.sh"; solve="${step%.md}.solve.sh"
      [[ -f "$solve" ]] || { echo "${C_YELLOW}no ${solve##*/}${C_RESET}"; SELFTEST_BROKEN+=("$C_ID: missing ${solve##*/}"); return; }
      with_challenge_env "$dir" timeout 600 bash "$solve" >> "$log" 2>&1
      res="$log_dir/$C_ID.$(basename "${step%.md}").tsv"
      _selftest_run_check "$dir" "$check" "$res" "$log"
      total=$(( total + $(grep -c . "$res" || true) ))
      while IFS=$'\t' read -r s d; do
        [[ "$s" == FAIL ]] && { failed=$(( failed + 1 )); SELFTEST_BAD+=("$C_ID ($(basename "${step%.md}")): $d"); }
      done < "$res"
    done
  else
    [[ -f "$dir/solve.sh" ]] || { echo "${C_YELLOW}no solve.sh${C_RESET}"; SELFTEST_BROKEN+=("$C_ID: missing solve.sh"); return; }
    with_challenge_env "$dir" timeout 600 bash "$dir/solve.sh" >> "$log" 2>&1
    res="$log_dir/$C_ID.tsv"
    _selftest_run_check "$dir" "$dir/validate.sh" "$res" "$log"
    total=$(grep -c . "$res" || true)
    while IFS=$'\t' read -r s d; do
      [[ "$s" == FAIL ]] && { failed=$(( failed + 1 )); SELFTEST_BAD+=("$C_ID: $d"); }
    done < "$res"
  fi
  if (( total == 0 )); then
    echo "${C_RED}validator produced no results${C_RESET}"; SELFTEST_BROKEN+=("$C_ID: no results ($log)")
  elif (( failed == 0 )); then
    echo "${C_GREEN}✔ $total/$total pass when solved${C_RESET}"
  else
    echo "${C_RED}✘ $failed of $total check(s) fail when solved${C_RESET} ($log)"
  fi
}
