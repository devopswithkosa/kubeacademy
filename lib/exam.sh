#!/usr/bin/env bash
# Exam mode: pick, set up, time, grade and report.
#
# State lives in $EXAM_DIR:
#   exam.env         EXAM_ID SEED EXAM_MINUTES TRACKS START END STATUS FINISHED_AT
#   questions        challenge dirs in question order (line N = question N)
#   setup_failed     ids whose setup failed (excluded from the score)
#   flags            question numbers flagged for review
#   logs/            setup logs
#   grade/           per-question validator output and results
#   timer.pid        background timer process

PASS_MARK="${PASS_MARK:-66}"
EXAM_ENV="$EXAM_DIR/exam.env"

exam_load() {
  EXAM_ID=""; SEED=""; EXAM_MINUTES=""; TRACKS=""; START=0; END=0; STATUS=""; FINISHED_AT=0
  # shellcheck source=/dev/null
  [[ -f "$EXAM_ENV" ]] && source "$EXAM_ENV"
  return 0
}

exam_save() {
  local tmp="$EXAM_ENV.tmp"
  {
    printf 'EXAM_ID=%q\nSEED=%q\nEXAM_MINUTES=%q\nTRACKS=%q\n' "$EXAM_ID" "$SEED" "$EXAM_MINUTES" "$TRACKS"
    printf 'START=%q\nEND=%q\nSTATUS=%q\nFINISHED_AT=%q\n' "$START" "$END" "$STATUS" "$FINISHED_AT"
  } > "$tmp"
  mv "$tmp" "$EXAM_ENV"
}

exam_active() {
  exam_load
  [[ "$STATUS" == setup || "$STATUS" == running || "$STATUS" == grading ]]
}

exam_questions() { [[ -f "$EXAM_DIR/questions" ]] && cat "$EXAM_DIR/questions"; }

exam_question_dir() { exam_questions | sed -n "${1}p"; }

exam_count() { exam_questions | grep -c . ; }

exam_total_weight() {
  local dir sum=0
  while read -r dir; do
    load_challenge "$dir"; sum=$(( sum + WEIGHT ))
  done < <(exam_questions)
  echo "$sum"
}

setup_failed() { grep -qx "$1" "$EXAM_DIR/setup_failed" 2>/dev/null; }

# Write a message to every open terminal (used by the background timer).
broadcast() {
  local msg="$1" t
  for t in /dev/pts/[0-9]*; do
    [[ -w "$t" ]] && { printf '\r\n\a'; printf '%s\n' "$msg" | sed 's/$/\r/'; } > "$t" 2>/dev/null
  done
  return 0
}

install_prompt_hook() {
  local rc="${KA_RC:-$HOME/.bashrc}"
  {
    printf '# Shows the remaining exam time in the prompt while a KubeAcademy exam is running.\n'
    printf '__KA_EXAM_ENV=%q\n' "$EXAM_ENV"
    cat <<'EOF'
__ka_ps1() {
  local f="$__KA_EXAM_ENV" end status rem
  [[ -f "$f" ]] || return 0
  status=$(sed -n 's/^STATUS=//p' "$f")
  [[ "$status" == running ]] || return 0
  end=$(sed -n 's/^END=//p' "$f")
  rem=$(( end - $(date +%s) ))
  (( rem < 0 )) && rem=0
  if (( rem <= 300 )); then printf '\033[0;31m'; elif (( rem <= 900 )); then printf '\033[1;33m'; else printf '\033[0;32m'; fi
  printf '[exam %02d:%02d]\033[0m ' $(( rem / 60 )) $(( rem % 60 ))
}
[[ "$PS1" == *__ka_ps1* ]] || PS1='$(__ka_ps1)'"$PS1"
EOF
  } > "$KA_HOME/prompt.sh"
  local line
  line="[ -f $(printf '%q' "$KA_HOME/prompt.sh") ] && . $(printf '%q' "$KA_HOME/prompt.sh")"
  grep -qF "$line" "$rc" 2>/dev/null || printf '\n# KubeAcademy exam timer\n%s\n' "$line" >> "$rc"
}

exam_usage() {
  cat <<EOF
Usage: lab exam [options]

  --count N        number of questions (default: random 8 or 9)
  --minutes M      time limit in minutes (default: 50)
  --seed S         reproducible question set (share it: "try exam seed 42")
  --track "A B"    tracks to draw from (default: cka)
  --yes            don't ask for confirmation
EOF
}

exam_start() {
  local count="" minutes=50 seed="" tracks="cka" yes=false
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --count) count="$2"; shift 2 ;;
      --minutes) minutes="$2"; shift 2 ;;
      --seed) seed="$2"; shift 2 ;;
      --track|--tracks) tracks="$2"; shift 2 ;;
      --yes|-y) yes=true; shift ;;
      -h|--help) exam_usage; return 0 ;;
      *) exam_usage; die "unknown option: $1" ;;
    esac
  done
  [[ "$minutes" =~ ^[0-9]+$ ]] || die "--minutes must be a number"

  if exam_active; then
    die "an exam is already in progress (status: $STATUS). Use 'lab status', 'lab submit' or 'lab reset'."
  fi
  if [[ -f "$KA_HOME/practice.env" ]]; then
    die "a practice challenge is still set up. Run 'lab cleanup' first so it doesn't interfere."
  fi
  api_up || die "cannot reach the Kubernetes API. Is the cluster ready? Try 'lab doctor'."

  [[ -n "$seed" ]] || seed=$(( $(date +%s) % 100000 ))
  RANDOM=$seed
  [[ -n "$count" ]] || count=$(( 8 + RANDOM % 2 ))

  local -a picked
  mapfile -t picked < <(pick_questions "$count" "$seed" $tracks)
  (( ${#picked[@]} > 0 )) || die "no exam-eligible challenges found for tracks: $tracks"
  (( ${#picked[@]} < count )) && warn "only ${#picked[@]} challenges satisfy the selection rules (asked for $count)"

  local dir est=0
  for dir in "${picked[@]}"; do load_challenge "$dir"; est=$(( est + MINUTES )); done

  header "KubeAcademy · Exam simulation"
  echo "  Questions : ${#picked[@]}  (tracks: $tracks)"
  echo "  Time limit: $minutes minutes (clock starts after setup) · estimated work ~$est min"
  echo "  Seed      : $seed   ${C_DIM}(lab exam --seed $seed replays this set)${C_RESET}"
  echo "  Pass mark : ${PASS_MARK}%"
  echo
  echo "  Setup takes 2-5 minutes. On Killercoda make sure at least $(( minutes + 10 )) minutes"
  echo "  remain in your session before you start."
  echo
  if [[ "$yes" != true ]]; then
    read -r -p "Start the exam? [y/N] " answer
    [[ "$answer" =~ ^[Yy] ]] || { echo "Cancelled."; return 0; }
  fi

  rm -rf "$EXAM_DIR"
  mkdir -p "$EXAM_DIR/logs" "$EXAM_DIR/grade"
  printf '%s\n' "${picked[@]}" > "$EXAM_DIR/questions"
  : > "$EXAM_DIR/setup_failed"
  : > "$EXAM_DIR/flags"

  EXAM_ID="$(date +%Y%m%d-%H%M%S)"; SEED="$seed"; EXAM_MINUTES="$minutes"; TRACKS="$tracks"
  START=0; END=0; STATUS=setup; FINISHED_AT=0
  exam_save

  # Disruptive challenges go last so they don't break the setup of the others.
  local -a order=()
  for dir in "${picked[@]}"; do load_challenge "$dir"; [[ "$DISRUPTIVE" == true ]] || order+=("$dir"); done
  for dir in "${picked[@]}"; do load_challenge "$dir"; [[ "$DISRUPTIVE" == true ]] && order+=("$dir"); done

  info "Preparing the exam environment..."
  local n=0 t0
  for dir in "${order[@]}"; do
    n=$(( n + 1 ))
    load_challenge "$dir"
    printf '  [%d/%d] setting up %-40s' "$n" "${#order[@]}" "challenge $n..."
    t0=$(date +%s)
    # Variant values are derived from the exam seed, so --seed replays the same exam exactly.
    local qnum
    qnum=$(grep -nxF "$dir" "$EXAM_DIR/questions" | cut -d: -f1)
    challenge_vars_generate "$dir" $(( (seed * 31 + qnum * 7919) % 32768 ))
    if run_challenge_script "$dir" setup.sh > "$EXAM_DIR/logs/$C_ID.setup.log" 2>&1; then
      printf '%s✔%s %ss\n' "$C_GREEN" "$C_RESET" "$(( $(date +%s) - t0 ))"
    else
      printf '%s✘ failed%s (excluded from score, log: %s)\n' "$C_RED" "$C_RESET" "$EXAM_DIR/logs/$C_ID.setup.log"
      echo "$C_ID" >> "$EXAM_DIR/setup_failed"
      # A half-applied disruptive setup could leave the cluster broken for the whole exam.
      if [[ "$DISRUPTIVE" == true && -f "$dir/restore.sh" ]]; then
        run_challenge_script "$dir" restore.sh >> "$EXAM_DIR/logs/$C_ID.setup.log" 2>&1 || true
      fi
    fi
  done

  START=$(date +%s); END=$(( START + minutes * 60 )); STATUS=running
  exam_save

  nohup "$KA_ROOT/lab" __timer >> "$EXAM_DIR/timer.log" 2>&1 &
  echo $! > "$EXAM_DIR/timer.pid"
  disown 2>/dev/null || true
  install_prompt_hook

  header "The clock is running: $minutes minutes"
  exam_overview
  echo
  echo "  Run ${C_BOLD}source ~/.bashrc${C_RESET} once to show the timer in your prompt."
  echo "  When time is up your exam is graded automatically."
  echo
  cmd_hints "lab q 1" "first question" "lab status" "time left" "lab flag <n>" "flag" "lab submit" "grade now" "lab" "menu"
}

exam_overview() {
  local dir i=0 total_w flag
  total_w=$(exam_total_weight)
  printf '\n  %-4s %-44s %-16s %s\n' "#" "Task" "Domain" "Weight"
  while read -r dir; do
    i=$(( i + 1 ))
    load_challenge "$dir"
    flag=""
    grep -qx "$i" "$EXAM_DIR/flags" 2>/dev/null && flag=" ${C_YELLOW}⚑${C_RESET}"
    if setup_failed "$C_ID"; then
      printf '  %-4s %s%-44s%s %-16s %s\n' "Q$i" "$C_DIM" "$(trunc "$TITLE" 44)" "$C_RESET" "$DOMAIN" "setup failed"
    else
      printf '  %-4s %-44s %-16s %3d%%%s\n' "Q$i" "$(trunc "$TITLE" 44)" "$DOMAIN" $(( WEIGHT * 100 / total_w )) "$flag"
    fi
  done < <(exam_questions)
}

exam_require() {
  exam_load
  [[ -n "$STATUS" ]] || die "no exam found. Start one with 'lab exam'."
}

exam_show_question() {
  exam_require
  local n="${1:-}" count
  count=$(exam_count)
  [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= count )) || die "usage: lab q <1-$count>"
  local dir total_w
  dir=$(exam_question_dir "$n")
  total_w=$(exam_total_weight)
  load_challenge "$dir"
  header "Question $n of $count  ·  weight $(( WEIGHT * 100 / total_w ))%  ·  $DOMAIN"
  if setup_failed "$C_ID"; then
    warn "Setup for this question failed, so it is excluded from your score."
  fi
  echo
  render_md "$dir/task.md"
  echo
  if [[ "$STATUS" == running ]]; then
    printf '%s  Time left: %s%s\n' "$C_DIM" "$(fmt_duration $(( END - $(date +%s) )))" "$C_RESET"
    cmd_hints "lab q $(( n % count + 1 ))" "next" "lab q $(( (n + count - 2) % count + 1 ))" "back" \
      "lab flag $n" "flag" "lab status" "all questions" "lab submit" "grade now" "lab" "menu"
  elif [[ "$STATUS" == finished ]]; then
    cmd_hints "lab review" "answers" "lab retry $n" "practise this one again" "lab reset" "clean up" "lab" "menu"
  fi
}

exam_flag() {
  exam_require
  local n="$1"
  [[ "$n" =~ ^[0-9]+$ ]] || die "usage: lab flag <question number>"
  if grep -qx "$n" "$EXAM_DIR/flags"; then
    grep -vx "$n" "$EXAM_DIR/flags" > "$EXAM_DIR/flags.tmp"; mv "$EXAM_DIR/flags.tmp" "$EXAM_DIR/flags"
    ok "Q$n unflagged"
  else
    echo "$n" >> "$EXAM_DIR/flags"; ok "Q$n flagged for review"
  fi
}

exam_status() {
  exam_require
  header "Exam $EXAM_ID  ·  status: $STATUS"
  case "$STATUS" in
    setup) echo "  Environment is still being prepared." ;;
    running) echo "  Time left: ${C_BOLD}$(fmt_duration $(( END - $(date +%s) )))${C_RESET} of $EXAM_MINUTES:00" ;;
    grading) echo "  Grading in progress..." ;;
    finished) echo "  Finished. See 'lab results' and 'lab review'." ;;
  esac
  exam_overview
}

exam_live_timer() {
  exam_require
  [[ "$STATUS" == running ]] || die "no exam is running"
  echo "Live exam timer (Ctrl-C to close; the exam keeps running)"
  local rem
  while exam_load && [[ "$STATUS" == running ]]; do
    rem=$(( END - $(date +%s) ))
    (( rem < 0 )) && rem=0
    printf '\r  ⏱  %s remaining   ' "$(fmt_duration "$rem")"
    sleep 1
  done
  echo; info "Exam status: $STATUS"
}

exam_timer_loop() {
  local warned="" t rem
  while true; do
    exam_load
    [[ "$STATUS" == running ]] || exit 0
    rem=$(( END - $(date +%s) ))
    for t in 900 300 60; do
      if (( rem <= t && rem > 0 )) && [[ " $warned " != *" $t "* ]]; then
        warned+=" $t"
        broadcast "⏰ [KubeAcademy] $(( t / 60 )) minute(s) remaining in your exam"
      fi
    done
    if (( rem <= 0 )); then
      broadcast "⏰ [KubeAcademy] TIME IS UP - stop working. Grading your exam now..."
      exam_finish auto
      exit 0
    fi
    sleep 5
  done
}

exam_submit() {
  exam_require
  [[ "$STATUS" == running ]] || die "no exam is running (status: $STATUS)"
  local flagged
  flagged=$(grep -c . "$EXAM_DIR/flags" 2>/dev/null || true)
  (( flagged > 0 )) && warn "you still have $flagged flagged question(s)"
  read -r -p "Submit now and grade? [y/N] " answer
  [[ "$answer" =~ ^[Yy] ]] || { echo "Keep going!"; return 0; }
  exam_finish manual
}

exam_finish() {
  local reason="$1"
  mkdir "$EXAM_DIR/grading.lock" 2>/dev/null || { info "grading already in progress"; return 0; }
  exam_load
  STATUS=grading; FINISHED_AT=$(date +%s); exam_save

  if [[ "$reason" == manual && -f "$EXAM_DIR/timer.pid" ]]; then
    kill "$(cat "$EXAM_DIR/timer.pid")" 2>/dev/null || true
  fi

  info "Grading..."
  grade_exam
  exam_load
  STATUS=finished; exam_save
  rmdir "$EXAM_DIR/grading.lock" 2>/dev/null || true

  cp "$EXAM_DIR/scores.tsv" "$RESULTS_DIR/exam-$EXAM_ID.tsv"
  write_markdown_report > "$RESULTS_DIR/exam-$EXAM_ID.md"

  if [[ "$reason" == auto ]]; then
    broadcast "$(print_report 2>&1)"
    broadcast "Run 'lab review' to see solutions, 'lab reset' to clean up."
  else
    print_report
    echo; echo "  Full report: $RESULTS_DIR/exam-$EXAM_ID.md"
    echo
    cmd_hints "lab review" "answers + solutions" "lab retry <n>" "practise one again" "lab reset" "clean up" "lab" "menu"
  fi
}

# Produces $EXAM_DIR/scores.tsv:
#   num id title domain weight passed total status
grade_exam() {
  local -a order=()
  local dir i=0
  # Grade disruptive questions first, then repair the cluster so the rest can be graded.
  while read -r dir; do
    i=$(( i + 1 )); load_challenge "$dir"; [[ "$DISRUPTIVE" == true ]] && order+=("$i")
  done < <(exam_questions)
  i=0
  while read -r dir; do
    i=$(( i + 1 )); load_challenge "$dir"; [[ "$DISRUPTIVE" == true ]] || order+=("$i")
  done < <(exam_questions)

  local -A row=()
  local n passed total status res
  for n in "${order[@]}"; do
    dir=$(exam_question_dir "$n")
    load_challenge "$dir"
    res="$EXAM_DIR/grade/$C_ID.tsv"
    : > "$res"
    if setup_failed "$C_ID"; then
      status=excluded
    else
      KA_RESULT_FILE="$res" with_challenge_env "$dir" \
        timeout 300 bash "$dir/validate.sh" > "$EXAM_DIR/grade/$C_ID.log" 2>&1
      status=graded
      [[ -s "$res" ]] || status=error
      if [[ "$DISRUPTIVE" == true && -f "$dir/restore.sh" ]] && ! { [[ -s "$res" ]] && ! grep -q '^FAIL' "$res"; }; then
        echo "  repairing the cluster after Q$n so the remaining questions can be graded..."
        run_challenge_script "$dir" restore.sh >> "$EXAM_DIR/grade/$C_ID.log" 2>&1 || true
        wait_api 240 || warn "API server still unreachable after restore"
        # Let Pods evicted or stalled during the outage come back before grading the rest.
        kubectl wait --for=condition=Ready nodes --all --timeout=180s >/dev/null 2>&1 || true
        sleep "${RESTORE_SETTLE:-45}"
      fi
    fi
    passed=$(grep -c '^PASS' "$res" || true)
    total=$(grep -c . "$res" || true)
    (( total > 0 && passed == total )) && progress_mark "$C_ID" exam
    row[$n]="$n	$C_ID	$TITLE	$DOMAIN	$WEIGHT	$passed	$total	$status"
  done

  : > "$EXAM_DIR/scores.tsv"
  for (( n = 1; n <= $(exam_count); n++ )); do
    printf '%s\n' "${row[$n]}" >> "$EXAM_DIR/scores.tsv"
  done
}

# Score of one question in hundredths of a weight point (partial credit per check).
_q_points() {
  local weight="$1" passed="$2" total="$3"
  (( total > 0 )) || { echo 0; return; }
  echo $(( weight * passed * 100 / total ))
}

# Sets REPORT_PCT and REPORT_MAX from a scores file.
_report_totals() {
  local file="$1" num id title domain weight passed total status max=0 got=0
  while IFS=$'\t' read -r num id title domain weight passed total status; do
    [[ "$status" == excluded ]] && continue
    max=$(( max + weight * 100 ))
    got=$(( got + $(_q_points "$weight" "$passed" "$total") ))
  done < "$file"
  REPORT_MAX=$max
  (( max > 0 )) && REPORT_PCT=$(( got * 100 / max )) || REPORT_PCT=0
}

print_report() {
  local file="${1:-$EXAM_DIR/scores.tsv}"
  [[ -f "$file" ]] || die "no results found"
  _report_totals "$file"
  local num id title domain weight passed total status pts mark
  header "Exam results"
  printf '  %-4s %-40s %-16s %-8s %s\n' "#" "Task" "Domain" "Checks" "Score"
  while IFS=$'\t' read -r num id title domain weight passed total status; do
    if [[ "$status" == excluded ]]; then
      printf '  %-4s %-40s %-16s %-8s %s\n' "Q$num" "$(trunc "$title" 40)" "$domain" "-" "excluded"
      continue
    fi
    pts=$(_q_points "$weight" "$passed" "$total")
    if (( total > 0 && passed == total )); then mark="$C_GREEN✔$C_RESET"
    elif (( passed > 0 )); then mark="$C_YELLOW~$C_RESET"
    else mark="$C_RED✘$C_RESET"; fi
    printf '  %-4s %-40s %-16s %-8s %s %d.%02d / %d\n' "Q$num" "$(trunc "$title" 40)" "$domain" "$passed/$total" "$mark" \
      $(( pts / 100 )) $(( pts % 100 )) "$weight"
  done < "$file"
  echo
  if (( REPORT_PCT >= PASS_MARK )); then
    printf '  %sTOTAL: %d%%  —  PASS%s (pass mark %d%%)\n' "$C_GREEN$C_BOLD" "$REPORT_PCT" "$C_RESET" "$PASS_MARK"
  else
    printf '  %sTOTAL: %d%%  —  FAIL%s (pass mark %d%%)\n' "$C_RED$C_BOLD" "$REPORT_PCT" "$C_RESET" "$PASS_MARK"
  fi
  print_domain_report "$file"
  if [[ -n "${START:-}" && "${FINISHED_AT:-0}" -gt 0 ]]; then
    echo
    local used=$(( FINISHED_AT - START ))
    (( used > EXAM_MINUTES * 60 )) && used=$(( EXAM_MINUTES * 60 ))
    echo "  Time used: $(fmt_duration "$used") of $EXAM_MINUTES:00   ·   seed: $SEED"
  fi
}

write_markdown_report() {
  local file="$EXAM_DIR/scores.tsv"
  _report_totals "$file"
  local num id title domain weight passed total status pts verdict=FAIL
  (( REPORT_PCT >= PASS_MARK )) && verdict=PASS
  local used=$(( FINISHED_AT - START ))
  (( used > EXAM_MINUTES * 60 )) && used=$(( EXAM_MINUTES * 60 ))
  cat <<EOF
# Exam results — $EXAM_ID

| | |
|---|---|
| Result | **$verdict — ${REPORT_PCT}%** (pass mark ${PASS_MARK}%) |
| Time used | $(fmt_duration "$used") of $EXAM_MINUTES:00 |
| Seed | \`$SEED\` (replay with \`lab exam --seed $SEED\`) |
| Tracks | $TRACKS |

| # | Task | Domain | Checks | Score |
|---|---|---|---|---|
EOF
  while IFS=$'\t' read -r num id title domain weight passed total status; do
    if [[ "$status" == excluded ]]; then
      echo "| Q$num | $title | $domain | — | excluded (setup failed) |"
    else
      pts=$(_q_points "$weight" "$passed" "$total")
      printf '| Q%s | %s | %s | %s/%s | %d.%02d / %s |\n' "$num" "$title" "$domain" "$passed" "$total" \
        $(( pts / 100 )) $(( pts % 100 )) "$weight"
    fi
  done < "$file"
  echo
  echo "## By domain"
  echo
  echo "| Domain | Score |"
  echo "|---|---|"
  local d p
  while IFS=$'\t' read -r d p; do echo "| $d | ${p}% |"; done < <(_domain_scores "$file")
  echo
  echo "## Failed checks"
  echo
  local any=false
  while IFS=$'\t' read -r num id title domain weight passed total status; do
    [[ -f "$EXAM_DIR/grade/$id.tsv" ]] || continue
    if grep -q '^FAIL' "$EXAM_DIR/grade/$id.tsv"; then
      any=true
      echo "### Q$num — $title (\`lab solution $id\`)"
      echo
      grep '^FAIL' "$EXAM_DIR/grade/$id.tsv" | cut -f2- | sed 's/^/- /'
      echo
    fi
  done < "$file"
  [[ "$any" == true ]] || echo "None — every check passed."
}

exam_results() {
  local file="${1:-}"
  if [[ -z "$file" ]]; then
    exam_load
    if [[ "$STATUS" == finished ]]; then
      print_report "$EXAM_DIR/scores.tsv"
      echo; echo "  Full report: $RESULTS_DIR/exam-$EXAM_ID.md"
      return
    fi
    file=$(ls -1t "$RESULTS_DIR"/exam-*.tsv 2>/dev/null | head -1)
    [[ -n "$file" ]] || die "no exam results yet"
  fi
  print_report "$file"
}

exam_history() {
  local f id
  header "Exam history"
  for f in $(ls -1t "$RESULTS_DIR"/exam-*.tsv 2>/dev/null); do
    id=$(basename "$f" .tsv); id=${id#exam-}
    _report_totals "$f"
    printf '  %-18s %3d%%  %s\n' "$id" "$REPORT_PCT" "$RESULTS_DIR/exam-$id.md"
  done
}

exam_review() {
  exam_require
  [[ "$STATUS" == finished ]] || die "review is available after the exam is graded (status: $STATUS)"
  local -a dirs
  mapfile -t dirs < <(exam_questions)
  local i=0 dir res a s d count=${#dirs[@]}
  while (( i >= 0 && i < count )); do
    dir="${dirs[$i]}"
    load_challenge "$dir"
    header "Q$(( i + 1 )) of $count · $TITLE"
    render_md "$dir/task.md"
    res="$EXAM_DIR/grade/$C_ID.tsv"
    if [[ -s "$res" ]]; then
      echo; echo "${C_BOLD}Your checks${C_RESET}"
      while IFS=$'\t' read -r s d; do
        if [[ "$s" == PASS ]]; then echo "  ${C_GREEN}✔${C_RESET} $d"; else echo "  ${C_RED}✘${C_RESET} $d"; fi
      done < "$res"
    fi
    echo
    render_md "$dir/solution.md"
    echo
    [[ -t 0 ]] || { i=$(( i + 1 )); continue; }
    cmd_hints "Enter" "next" "b" "back" "r" "practise this one again" "q" "quit"
    read -r -p "  > " a
    case "$a" in
      b|B) (( i > 0 )) && i=$(( i - 1 )) ;;
      r|R) exam_retry $(( i + 1 )); return ;;
      q|Q) break ;;
      *) i=$(( i + 1 )) ;;
    esac
  done
  echo
  cmd_hints "lab retry <n>" "practise one again" "lab reset" "clean up" "lab" "menu"
}

exam_reset() {
  exam_load
  [[ -n "$STATUS" ]] || { info "nothing to reset"; return 0; }
  if [[ "$STATUS" == running ]]; then
    read -r -p "An exam is still running. Abandon it and clean up? [y/N] " answer
    [[ "$answer" =~ ^[Yy] ]] || return 0
  fi
  [[ -f "$EXAM_DIR/timer.pid" ]] && kill "$(cat "$EXAM_DIR/timer.pid")" 2>/dev/null || true
  info "Cleaning up exam resources..."
  local dir
  while read -r dir; do
    load_challenge "$dir"
    printf '  %-40s' "$C_ID"
    if [[ -f "$dir/restore.sh" ]]; then run_challenge_script "$dir" restore.sh >/dev/null 2>&1 || true; fi
    if run_challenge_script "$dir" cleanup.sh >/dev/null 2>&1; then echo "${C_GREEN}✔${C_RESET}"; else echo "${C_YELLOW}partial${C_RESET}"; fi
    rm -rf "${STATE_ROOT:?}/$C_ID"
  done < <(exam_questions | sed '1!G;h;$!d')
  rm -rf "$EXAM_DIR"
  ok "Exam environment cleaned up. Results are kept in $RESULTS_DIR"
}

# Practise one question from the finished exam on its own (cleans up the exam first).
exam_retry() {
  exam_require
  local n="${1:-}" count dir
  count=$(exam_count)
  [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= count )) || die "usage: lab retry <1-$count>"
  [[ "$STATUS" == finished ]] || die "finish the exam first ('lab submit'), or 'lab reset' to abandon it"
  dir=$(exam_question_dir "$n")
  load_challenge "$dir"
  local id="$C_ID" saved=""
  # Keep the exact variant from the exam so the retry matches what was graded.
  if [[ -f "$(challenge_vars_file "$id")" ]]; then
    saved=$(mktemp); cp "$(challenge_vars_file "$id")" "$saved"
  fi
  exam_reset
  if [[ -n "$saved" ]]; then
    mkdir -p "$STATE_ROOT/$id"; mv "$saved" "$(challenge_vars_file "$id")"
  fi
  KA_KEEP_VARS=1 practice_start "$id"
}

# ----------------------------------------------------------------- weak areas

# _domain_scores <scores.tsv...>  -> "domain<TAB>percent" lines, weakest first
_domain_scores() {
  awk -F'\t' '
    $8 != "excluded" && $5 > 0 {
      max[$4] += $5 * 100
      if ($7 > 0) got[$4] += $5 * $6 * 100 / $7
    }
    END { for (d in max) printf "%s\t%d\n", d, got[d] * 100 / max[d] }
  ' "$@" | sort -t$'\t' -k2,2n
}

# print_domain_report <scores.tsv...>: per-domain bars and what to practise next.
print_domain_report() {
  local domain pct bar color weak=()
  echo
  echo "  ${C_BOLD}By domain${C_RESET}"
  while IFS=$'\t' read -r domain pct; do
    bar=$(printf '%*s' $(( pct / 5 )) '' | tr ' ' '#')
    if (( pct >= 80 )); then color="$C_GREEN"; elif (( pct >= PASS_MARK )); then color="$C_YELLOW"; else color="$C_RED"; weak+=("$domain"); fi
    printf '    %-16s %s%3d%%  %-20s%s\n' "$domain" "$color" "$pct" "$bar" "$C_RESET"
  done < <(_domain_scores "$@")
  (( ${#weak[@]} )) || return 0

  echo
  echo "  ${C_BOLD}Practise next${C_RESET} ${C_DIM}(not solved yet, in your weakest domains)${C_RESET}"
  local dir shown=0 per
  for domain in "${weak[@]}"; do
    per=0
    while read -r dir; do
      (( shown >= 6 )) && break 2
      (( per >= 3 )) && break
      load_challenge "$dir"
      [[ "$DOMAIN" == "$domain" && "$TYPE" == task ]] || continue
      progress_solved "$C_ID" && continue
      printf '    lab start %-32s %s%s%s\n' "$C_ID" "$C_DIM" "$TITLE" "$C_RESET"
      shown=$(( shown + 1 )); per=$(( per + 1 ))
    done < <(challenge_dirs)
  done
}
