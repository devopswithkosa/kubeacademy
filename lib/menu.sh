#!/usr/bin/env bash
# Beginner helpers: `lab` (where am I), `lab menu` (numbered menu), `lab guide`.

# What is active right now and what to run next.
cmd_where() {
  exam_load
  practice_load
  header "KubeAcademy"
  case "$STATUS" in
    running)
      echo "  ${C_BOLD}An exam is running${C_RESET} — $(fmt_duration $(( END - $(date +%s) ))) left, $(exam_count) questions."
      echo
      echo "  lab q 1        read question 1 (lab q 2, lab q 3, ...)"
      echo "  lab status     time left and question list"
      echo "  lab flag <n>   mark a question to come back to"
      echo "  lab submit     finish now and get your score"
      ;;
    setup|grading)
      echo "  The exam is being ${STATUS/setup/set up}. Wait a moment, then run 'lab'."
      ;;
    finished)
      echo "  ${C_BOLD}Your exam is finished.${C_RESET}"
      echo
      echo "  lab results    your score"
      echo "  lab review     what you got wrong + solutions"
      echo "  lab reset      clean the cluster (do this before anything else)"
      ;;
    *)
      if [[ -n "$P_ID" ]]; then
        local dir
        dir=$(challenge_dir "$P_ID") && load_challenge "$dir"
        if [[ "$TYPE" == guided ]]; then
          echo "  ${C_BOLD}Working on:${C_RESET} $TITLE  (step $P_STEP of $(guided_step_count))"
          echo
          echo "  lab task       show the current step again"
          echo "  lab check      check this step and move to the next"
          echo "  lab solution   answer for this step"
          echo "  lab step <n>   jump to another step"
        else
          echo "  ${C_BOLD}Working on:${C_RESET} $TITLE  ($P_ID)"
          echo
          echo "  lab task       show the task again"
          echo "  lab check      check your work"
          echo "  lab hint       get a hint"
          echo "  lab solution   show the answer"
        fi
        echo "  lab cleanup    finish and remove it (do this before starting another)"
      else
        echo "  Nothing is running. Pick something to do:"
        echo
        echo "  lab            open the menu (easiest)"
        echo "  lab list       all challenges          lab start <id|#>   practise one"
        echo "  lab exam       50-minute mock exam     lab guide          how everything works"
      fi
      ;;
  esac
  echo
  echo "${C_DIM}  All commands: lab help${C_RESET}"
}

cmd_guide() {
  if [[ -t 1 ]] && command -v less >/dev/null 2>&1; then
    render_md "$KA_ROOT/GUIDE.md" | less -R
  else
    render_md "$KA_ROOT/GUIDE.md"
  fi
}

# Run an action without letting `die` close the menu, then pause.
_menu_run() {
  ( "$@" )
  echo
  read -r -p "${C_DIM}Press Enter to go back to the menu...${C_RESET}" _
}

_menu_pick_challenge() {
  local kind="$1" track dir
  local -a tracks=() ids=() labels=()
  if [[ "$kind" == guided ]]; then
    track=guided
  else
    for dir in "$CHALLENGES_DIR"/*/; do
      track=$(basename "$dir")
      [[ "$track" == guided ]] && continue
      compgen -G "$dir*/challenge.conf" >/dev/null && tracks+=("$track")
    done
    echo
    PS3="Which track? "
    select track in "${tracks[@]}" "back"; do
      [[ -n "$track" ]] && break
    done
    [[ "$track" == back ]] && return 0
  fi
  while read -r dir; do
    load_challenge "$dir"
    [[ "$C_TRACK" == "$track" ]] || continue
    ids+=("$C_ID")
    labels+=("$(printf '%-45s %s, ~%s min' "${TITLE:0:45}" "$DIFFICULTY" "$MINUTES")")
  done < <(challenge_dirs)
  (( ${#ids[@]} > 0 )) || { warn "no challenges in $track"; return 0; }
  echo
  local choice i
  PS3="Which challenge? "
  select choice in "${labels[@]}" "back"; do
    [[ -n "$choice" ]] && break
  done
  [[ "$choice" == back ]] && return 0
  for i in "${!labels[@]}"; do
    if [[ "${labels[$i]}" == "$choice" ]]; then
      if ( practice_start "${ids[$i]}" ); then
        echo; ok "Now solve it in this terminal. Run 'lab check' when ready (or 'lab menu' again)."
        MENU_EXIT=1
      else
        read -r -p "${C_DIM}Press Enter to go back to the menu...${C_RESET}" _
      fi
      return 0
    fi
  done
}

_menu_ask_number() {
  local prompt="$1" n
  read -r -p "$prompt" n
  echo "$n"
}

cmd_menu() {
  [[ -t 0 ]] || die "lab menu needs an interactive terminal"
  local choice
  while true; do
    clear 2>/dev/null || true
    cmd_where
    exam_load
    practice_load
    local -a options
    case "$STATUS" in
      running)  options=("Read a question" "Status / time left" "Flag a question" "Submit and grade" "Quit") ;;
      finished) options=("My results" "Review answers + solutions" "Reset (clean up the exam)" "Quit") ;;
      setup|grading) options=("Refresh" "Quit") ;;
      *)
        if [[ -n "$P_ID" ]]; then
          options=("Show the task" "Check my work" "Hint" "Solution" "Clean up (finish)" "Quit")
        else
          options=("Practise a challenge" "Guided best-practice lab" "Start a 50-minute mock exam"
                   "Read the guide" "Check my cluster (doctor)" "Quit")
        fi ;;
    esac
    echo
    PS3="Choose a number: "
    select choice in "${options[@]}"; do
      [[ -n "$choice" ]] && break
    done
    case "$choice" in
      "Read a question") _menu_run exam_show_question "$(_menu_ask_number "Question number: ")" ;;
      "Status / time left") _menu_run exam_status ;;
      "Flag a question") _menu_run exam_flag "$(_menu_ask_number "Question number: ")" ;;
      "Submit and grade") _menu_run exam_submit ;;
      "My results") _menu_run exam_results ;;
      "Review answers + solutions") _menu_run exam_review ;;
      "Reset (clean up the exam)") _menu_run exam_reset ;;
      "Show the task") _menu_run practice_task ;;
      "Check my work") _menu_run practice_check ;;
      "Hint") _menu_run practice_hint ;;
      "Solution") _menu_run practice_solution ;;
      "Clean up (finish)") _menu_run practice_cleanup ;;
      "Practise a challenge") _menu_pick_challenge task; [[ -n "${MENU_EXIT:-}" ]] && return 0 ;;
      "Guided best-practice lab") _menu_pick_challenge guided; [[ -n "${MENU_EXIT:-}" ]] && return 0 ;;
      "Start a 50-minute mock exam")
        ( exam_start )
        exam_load
        [[ "$STATUS" == running ]] && return 0   # leave the menu so the candidate can work
        read -r -p "${C_DIM}Press Enter to go back to the menu...${C_RESET}" _ ;;
      "Read the guide") cmd_guide ;;
      "Check my cluster (doctor)") _menu_run cmd_doctor ;;
      "Refresh") ;;
      "Quit") return 0 ;;
    esac
  done
}
