#!/usr/bin/env bash
# Practice mode: one challenge at a time, no timer, unlimited checks.
# Guided challenges (TYPE=guided) walk through steps/NN-*.md with a check per step.
#
# State: $KA_HOME/practice.env  ->  P_ID  P_STEP  P_HINT

PRACTICE_ENV="$KA_HOME/practice.env"

practice_load() {
  P_ID=""; P_STEP=1; P_HINT=0
  # shellcheck source=/dev/null
  [[ -f "$PRACTICE_ENV" ]] && source "$PRACTICE_ENV"
  return 0
}

practice_save() {
  printf 'P_ID=%q\nP_STEP=%q\nP_HINT=%q\n' "$P_ID" "$P_STEP" "$P_HINT" > "$PRACTICE_ENV"
}

# Resolve an explicit id argument or fall back to the active practice challenge.
practice_target() {
  local ref="${1:-}"
  if [[ -z "$ref" ]]; then
    practice_load
    [[ -n "$P_ID" ]] || die "no active challenge. Start one with 'lab start <id>' (see 'lab list')."
    ref="$P_ID"
  fi
  local dir
  dir=$(challenge_dir "$ref") || die "unknown challenge: $ref (see 'lab list')"
  [[ -n "$dir" ]] || die "unknown challenge: $ref"
  load_challenge "$dir"
}

guided_steps() { ls -1 "$C_DIR"/steps/[0-9]*.md 2>/dev/null | sort; }
guided_step_file() { guided_steps | sed -n "${1}p"; }
guided_step_count() { guided_steps | grep -c . ; }

practice_start() {
  local ref="${1:-}"
  [[ -n "$ref" ]] || die "usage: lab start <id|number>   (see 'lab list')"
  exam_active && die "an exam is in progress. Finish it ('lab submit') or 'lab reset' first."
  local dir
  dir=$(challenge_dir "$ref") || die "unknown challenge: $ref (see 'lab list')"
  [[ -n "$dir" ]] || die "unknown challenge: $ref"
  load_challenge "$dir"

  practice_load
  if [[ -n "$P_ID" && "$P_ID" != "$C_ID" ]]; then
    die "'$P_ID' is still set up. Run 'lab cleanup' first."
  fi
  local missing
  missing=$(missing_requirements)
  [[ -z "$missing" ]] || die "this challenge needs: $missing"
  api_up || die "cannot reach the Kubernetes API. Try 'lab doctor'."

  # A fresh variant each time, unless one was handed over (lab retry keeps the exam's values).
  if [[ -z "${KA_KEEP_VARS:-}" || ! -f "$(challenge_vars_file "$C_ID")" ]]; then
    challenge_vars_generate "$dir" || die "vars.sh failed for $C_ID"
  fi
  header "Setting up: $TITLE"
  if [[ "$DISRUPTIVE" == true ]]; then
    warn "This challenge deliberately breaks part of the cluster. 'lab cleanup' restores it."
  fi
  if ! run_challenge_script "$dir" setup.sh; then
    err "setup failed. Run 'lab cleanup $C_ID' and try again, or open an issue."
    P_ID="$C_ID"; P_STEP=1; P_HINT=0; practice_save
    return 1
  fi
  P_ID="$C_ID"; P_STEP=1; P_HINT=0; practice_save
  echo
  practice_task
}

practice_task() {
  practice_target "${1:-}"
  if [[ "$TYPE" == guided ]]; then
    practice_load
    if (( P_STEP == 1 )) && [[ -f "$C_DIR/intro.md" ]]; then
      header "$TITLE"
      render_md "$C_DIR/intro.md"
    fi
    guided_show_step "$P_STEP"
  else
    header "$TITLE  ·  $DOMAIN  ·  ~${MINUTES} min"
    render_md "$C_DIR/task.md"
    [[ -n "$VIDEO" ]] && echo "  ${C_DIM}▶ Video walkthrough: $VIDEO${C_RESET}"
  fi
  echo
  practice_hints
}

practice_hints() {
  if [[ "$TYPE" == guided ]]; then
    cmd_hints "lab check" "check this step" "lab solution" "answer" "lab step <n>" "jump" "lab cleanup" "finish" "lab" "menu"
  else
    cmd_hints "lab check" "check" "lab hint" "a nudge" "lab solution" "answer" "lab cleanup" "finish" "lab" "menu"
  fi
}

guided_show_step() {
  local n="$1" count file
  count=$(guided_step_count)
  file=$(guided_step_file "$n")
  [[ -n "$file" ]] || die "step $n does not exist (1-$count)"
  echo
  printf '%s── Step %d of %d ──%s\n' "$C_BOLD$C_BLUE" "$n" "$count" "$C_RESET"
  render_md "$file"
}

practice_step() {
  practice_load
  [[ -n "$P_ID" ]] || die "no active challenge"
  practice_target "$P_ID"
  [[ "$TYPE" == guided ]] || die "'$P_ID' is not a guided challenge"
  local n="${1:-$P_STEP}"
  [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= $(guided_step_count) )) || die "usage: lab step <1-$(guided_step_count)>"
  P_STEP=$n; practice_save
  guided_show_step "$n"
}

practice_check() {
  practice_target "${1:-}"
  if [[ "$TYPE" == guided ]]; then
    practice_load
    local file check count
    count=$(guided_step_count)
    file=$(guided_step_file "$P_STEP")
    check="${file%.md}.check.sh"
    header "Checking step $P_STEP of $count"
    if [[ ! -f "$check" ]] || run_challenge_script "$C_DIR" "steps/$(basename "$check")"; then
      if (( P_STEP < count )); then
        P_STEP=$(( P_STEP + 1 )); practice_save
        ok "Step complete!"
        guided_show_step "$P_STEP"
      else
        progress_mark "$C_ID" guided
        echo; ok "${C_BOLD}All $count steps complete — nice work!${C_RESET} Run 'lab cleanup' when you're done."
      fi
    else
      echo; warn "Not quite. Fix the failing checks and run 'lab check' again ('lab solution' shows the answer)."
    fi
    echo; practice_hints
  else
    header "Checking: $TITLE"
    if run_challenge_script "$C_DIR" validate.sh; then
      progress_mark "$C_ID" practice
      echo; ok "${C_BOLD}Challenge solved!${C_RESET} Run 'lab cleanup' when you're done."
    else
      echo; warn "Keep going. 'lab hint' gives a nudge, 'lab solution' shows the answer."
    fi
    echo; practice_hints
  fi
}

practice_hint() {
  practice_target "${1:-}"
  if [[ "$TYPE" == guided ]]; then
    die "guided challenges explain each step; use 'lab solution' for the answer to the current step"
  fi
  [[ -f "$C_DIR/hints.md" ]] || die "no hints for this challenge — try 'lab solution'"
  practice_load
  local total
  total=$(awk '/^---$/ { n++ } END { print n + 1 }' "$C_DIR/hints.md")
  local idx=$(( P_HINT + 1 ))
  (( idx > total )) && idx=$total
  printf '%sHint %d of %d%s\n' "$C_BOLD" "$idx" "$total" "$C_RESET"
  awk -v want="$idx" '/^---$/ { n++; next } n + 1 == want { print }' "$C_DIR/hints.md"
  if [[ "$P_ID" == "$C_ID" ]]; then P_HINT=$idx; practice_save; fi
}

practice_solution() {
  practice_target "${1:-}"
  if [[ "$TYPE" == guided ]]; then
    practice_load
    local file
    file=$(guided_step_file "$P_STEP")
    header "Step $P_STEP solution"
    render_md_after "$file"
  else
    header "Solution: $TITLE"
    render_md "$C_DIR/solution.md"
  fi
}

practice_cleanup() {
  practice_target "${1:-}"
  info "Cleaning up $C_ID..."
  [[ -f "$C_DIR/restore.sh" ]] && { run_challenge_script "$C_DIR" restore.sh || true; }
  run_challenge_script "$C_DIR" cleanup.sh || warn "cleanup reported errors"
  rm -rf "${STATE_ROOT:?}/$C_ID"
  practice_load
  [[ "$P_ID" == "$C_ID" ]] && rm -f "$PRACTICE_ENV"
  ok "Done."
}

# Clean up the active challenge and set it up again from scratch.
practice_restart() {
  practice_load
  [[ -n "$P_ID" ]] || die "no active challenge"
  local id="$P_ID"
  practice_cleanup "$id"
  practice_start "$id"
}
