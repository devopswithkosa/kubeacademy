#!/usr/bin/env bash
# The KubeAcademy app: the screens behind `lab`.
#
# Flow:
#   home ─┬─ mock exam presets ──────────────▶ (shell) exam running ──▶ exam finished ─┬─ review
#         ├─ CKA / troubleshooting / guided ─▶ challenge ─▶ (shell) practising        └─ practise a question again
#         ├─ progress · guide · cluster check
#         └─ exit
#
# Screens return 0 to go back to the dispatcher (which picks the screen for the current state)
# or 1 to leave the app. Work that must run in the plain terminal (setup output, the question
# text) is queued in APP_AFTER and runs after the UI has closed.

APP_AFTER=()
APP_NOTE=""

app_main() {
  ka_worker >/dev/null 2>&1; ka_controlplane >/dev/null 2>&1
  _app_cluster_status
  APP_AFTER=(); APP_NOTE=""
  ui_enter
  local rc
  while true; do
    exam_load; practice_load
    case "$STATUS" in
      running) screen_exam_running ;;
      finished) screen_exam_finished ;;
      setup|grading)
        ui_alert "The exam is being ${STATUS/setup/set up}." "Give it a moment, then run 'lab' again."
        false ;;
      *) if [[ -n "$P_ID" ]]; then screen_practice; else screen_home; fi ;;
    esac
    rc=$?
    (( rc == 0 )) || break
  done
  ui_leave
  clear
  if (( ${#APP_AFTER[@]} )); then "${APP_AFTER[@]}"; fi
  [[ -n "$APP_NOTE" ]] && { echo; printf '%s\n' "$APP_NOTE"; }
  return 0
}

_app_cluster_status() {
  local ready total
  if api_up; then
    total=$(kubectl get nodes --no-headers 2>/dev/null | grep -c .)
    ready=$(kubectl get nodes --no-headers 2>/dev/null | grep -c ' Ready')
    APP_CLUSTER="cluster $SYM_OK $ready/$total nodes Ready"
  else
    APP_CLUSTER="cluster $SYM_FAIL unreachable"
  fi
}

_st_home() {
  if [[ -z "${APP_HOME_STATUS:-}" ]]; then
    progress_all
    APP_HOME_STATUS="$APP_CLUSTER  $SYM_DOT  $PROG_DONE/$PROG_TOTAL solved"
  fi
  printf '%s' "$APP_HOME_STATUS"
}

_st_exam() {
  exam_load
  local rem=$(( END - $(date +%s) ))
  (( rem < 0 )) && rem=0
  printf '%s %s left  %s  exam in progress' "$SYM_CLOCK" "$(fmt_duration "$rem")" "$SYM_DOT"
}

_watch_exam() { exam_load; [[ "$STATUS" != running ]]; }

# Markdown as preview-pane text: headings styled, markup stripped, code dimmed.
_md_preview() {
  fill_placeholders "$1" |
    awk -v bullet="${SYM_DOT/·/•}" '
      function flush() { if (para != "") print para; para = "" }
      /^<!-- solution -->/ { exit }
      /^```/ { flush(); incode = !incode; next }
      incode { print "~   " $0; next }
      /^ *<\/?[a-z]/ || /^!\[/ { next }
      { gsub(/\*\*/, ""); gsub(/`/, "") }
      /^> \[!/ { next }
      { sub(/^> ?/, "") }
      /^[ \t]*$/ { flush(); print ""; next }
      /^#+ / { flush(); sub(/^#+ /, ""); print "# " $0; next }
      /^ *[-*] / { flush(); sub(/^ *[-*] /, bullet " "); para = $0; next }
      /^ *[0-9]+[.)] / { flush(); sub(/^ +/, ""); para = $0; next }
      /^\|[ -:|]*-[ -:|]*\|$/ { next }
      /^\|/ { flush(); row = $0; gsub(/^\| *| *\|$/, "", row); gsub(/ *\| */, "   ", row); print " " row; next }
      { line = $0; sub(/^ +/, "", line); para = (para == "" ? line : para " " line) }
      END { flush() }
    ' | cat -s
}

_level_label() {
  case "$1" in easy) echo "easy" ;; medium) echo "medium" ;; hard) echo "hard" ;; *) echo "$1" ;; esac
}

_ui_reset_inputs() {
  UI_TITLE=""; UI_STATUS_FN=""; UI_HEADING=""; UI_LABELS=(); UI_METAS=(); UI_COLORS=()
  UI_PREVIEW_FN=""; UI_HINTS=""; UI_START=0; UI_WATCH_FN=""; UI_LIVE=""
}

# ===================================================================== home

screen_home() {
  local -a acts=()
  _ui_reset_inputs
  APP_HOME_STATUS=""
  _st_home >/dev/null   # compute once in this shell; the header reuses it
  UI_TITLE="Home"; UI_STATUS_FN=_st_home; UI_PREVIEW_FN=_pv_home
  UI_HEADING="What would you like to do?"
  _add() { UI_LABELS+=("$1"); UI_METAS+=("$2"); UI_COLORS+=("${3:-}"); acts+=("$4"); }

  _add "Take a mock exam"             "50 min"  "$U_BOLD"  exam
  local track
  for track in cka youtube troubleshooting guided community; do
    progress_track "$track"
    (( PROG_TOTAL )) || continue
    case "$track" in
      cka) _add "CKA exam questions" "$PROG_DONE/$PROG_TOTAL $SYM_OK" "" "track:cka" ;;
      youtube) _add "Video questions (YouTube)" "$PROG_DONE/$PROG_TOTAL $SYM_OK" "" "track:youtube" ;;
      troubleshooting) _add "Troubleshooting tickets" "$PROG_DONE/$PROG_TOTAL $SYM_OK" "" "track:troubleshooting" ;;
      guided) _add "Guided best-practice labs" "$PROG_DONE/$PROG_TOTAL $SYM_OK" "" "track:guided" ;;
      *) _add "${track^} challenges" "$PROG_DONE/$PROG_TOTAL $SYM_OK" "" "track:$track" ;;
    esac
  done
  _add "" "" "" ""
  _add "My progress & exam history"  ""  "" progress
  _add "How KubeAcademy works"        ""  "" guide
  _add "Check my cluster"             ""  "" doctor
  _add "" "" "" ""
  _add "Exit to the shell"            ""  "$U_DIM" quit
  APP_HOME_ACTS=("${acts[@]}")

  while true; do
    UI_START=${APP_HOME_SEL:-0}
    ui_select || return 1
    APP_HOME_SEL=$UI_SEL
    case "${APP_HOME_ACTS[$UI_SEL]}" in
      exam) screen_exam_presets || return 1 ;;
      track:*) screen_browse "${APP_HOME_ACTS[$UI_SEL]#track:}" || return 1 ;;
      progress) ui_view "My progress" progress_report ;;
      guide) ui_view "How KubeAcademy works" render_md "$KA_ROOT/GUIDE.md" ;;
      doctor) ui_view "Cluster check" cmd_doctor; _app_cluster_status ;;
      quit) return 1 ;;
    esac
    return 0   # rebuild the home screen (counts may have changed)
  done
}

_pv_home() {
  case "${APP_HOME_ACTS[$1]}" in
    exam)
      cat <<EOF
# Mock exam
~ Random CKA-style questions on this cluster

 8-9 questions are drawn at random and set up for
 you. Then a 50-minute clock starts.

 When time is up your work is graded
 automatically, with partial credit per check.
 66% passes, like the real CKA.

+ Afterwards: review every answer, see the
+ solutions, and practise any question again.

! Start with 60+ minutes left in your session.
EOF
      local last
      last=$(ls -1t "$RESULTS_DIR"/exam-*.tsv 2>/dev/null | head -1)
      if [[ -n "$last" ]]; then _report_totals "$last"; echo; echo "~ Last exam: ${REPORT_PCT}%"; fi ;;
    track:cka)
      progress_track cka
      cat <<EOF
# CKA exam questions
~ $PROG_DONE of $PROG_TOTAL solved

 Every question that can appear in a mock exam,
 to practise one at a time. No timer, with
 hints and full solutions.

 Most are randomised: names and values change
 every time you start one.

 Topics: etcd backup & restore, kubeadm,
 RBAC, certificates, static Pods, CRDs, Helm,
 Kustomize, HPA, rollouts, scheduling, network
 policy, DNS, Ingress, Gateway API, storage.
EOF
      ;;
    track:youtube)
      progress_track youtube
      cat <<EOF
# Video questions
~ $PROG_DONE of $PROG_TOTAL solved

 The CKA exam questions from the DevOps with
 Kosa YouTube series. Same names and values as
 the video, so you can follow along.

 Watch the walkthrough, then solve it here
 on a real cluster and check your work.
EOF
      ;;
    track:troubleshooting)
      progress_track troubleshooting
      cat <<EOF
# Troubleshooting tickets
~ $PROG_DONE of $PROG_TOTAL solved

 Something is broken. You get the symptom,
 like an on-call ticket. Find the cause and fix it.

 CrashLoopBackOff, ImagePullBackOff, OOMKilled,
 Pending pods, empty Services, failing probes,
 RBAC, NetworkPolicies, CoreDNS, kubelet,
 kube-scheduler, controller-manager, kubeconfig...
EOF
      ;;
    track:guided)
      progress_track guided
      cat <<EOF
# Guided best-practice labs
~ $PROG_DONE of $PROG_TOTAL completed

 Learn one practice at a time, in small steps.
 Each step explains why, tells you what to do,
 and is checked before you move on.

 Probes, resources and QoS, rollouts, PDBs,
 security contexts, Pod Security, RBAC,
 network policies, StatefulSets, etcd backup,
 Helm, Kustomize and more.
EOF
      ;;
    track:*)
      echo "# ${APP_HOME_ACTS[$1]#track:} challenges"
      echo " Challenges added by you or the community." ;;
    progress) echo "# My progress"; echo " Solved challenges per track and every exam"; echo " you've taken, with links to the full reports." ;;
    guide) echo "# How KubeAcademy works"; echo " The start-here guide: every flow, the"; echo " cleanup cheat sheet and exam tips." ;;
    doctor) echo "# Check my cluster"; echo " API server, nodes, ssh to the worker and the"; echo " tools some challenges need."; echo; echo "~ $APP_CLUSTER" ;;
    quit) echo "# Exit"; echo " Back to the shell. Type 'lab' to return." ;;
  esac
}

# ===================================================================== browse

screen_browse() {
  local track="$1" dir
  APP_IDS=()
  _ui_reset_inputs
  case "$track" in
    cka) UI_TITLE="CKA exam questions" ;;
    youtube) UI_TITLE="Video questions" ;;
    troubleshooting) UI_TITLE="Troubleshooting tickets" ;;
    guided) UI_TITLE="Guided labs" ;;
    *) UI_TITLE="${track^} challenges" ;;
  esac
  UI_STATUS_FN=_st_home; UI_PREVIEW_FN=_pv_challenge
  UI_HEADING="Pick one to practise   ($SYM_OK solved  $SYM_TODO not yet)"
  while read -r dir; do
    load_challenge "$dir"
    [[ "$C_TRACK" == "$track" ]] || continue
    APP_IDS+=("$C_ID")
    if progress_solved "$C_ID"; then
      UI_LABELS+=("$SYM_OK $TITLE"); UI_COLORS+=("$U_GREEN")
    else
      UI_LABELS+=("$SYM_TODO $TITLE"); UI_COLORS+=("")
    fi
    UI_METAS+=("$(_level_label "$DIFFICULTY") $SYM_DOT ${MINUTES}m")
  done < <(challenge_dirs)

  local -a labels=("${UI_LABELS[@]}") metas=("${UI_METAS[@]}") colors=("${UI_COLORS[@]}")
  local title="$UI_TITLE" heading="$UI_HEADING" pick=0
  while true; do
    UI_TITLE="$title"; UI_HEADING="$heading"; UI_PREVIEW_FN=_pv_challenge
    UI_LABELS=("${labels[@]}"); UI_METAS=("${metas[@]}"); UI_COLORS=("${colors[@]}"); UI_START=$pick
    if ! ui_select; then (( UI_QUIT )) && return 1; return 0; fi
    pick=$UI_SEL
    screen_challenge "${APP_IDS[$pick]}" && continue
    return 1
  done
}

_pv_challenge() {
  _challenge_preview "${APP_IDS[$1]}"
}

_challenge_preview() {
  local id="$1" dir missing
  dir=$(challenge_dir "$id") || return
  load_challenge "$dir"
  echo "# $TITLE"
  echo "~ $DOMAIN $SYM_DOT $(_level_label "$DIFFICULTY") $SYM_DOT ~$MINUTES min$( [[ "$TYPE" == guided ]] && echo " $SYM_DOT $(ls "$dir"/steps/[0-9]*.md 2>/dev/null | wc -l | tr -d ' ') steps")"
  if progress_solved "$id"; then echo "+ $SYM_OK solved"; fi
  [[ -n "$VIDEO" ]] && echo "~ ▶ Video: $VIDEO"
  [[ "$DISRUPTIVE" == true ]] && echo "! Breaks part of the cluster on purpose (repaired on cleanup)"
  missing=$(missing_requirements)
  [[ -n "$missing" ]] && echo "- Needs: $missing"
  echo
  if [[ "$TYPE" == guided ]]; then _md_preview "$dir/intro.md"; else _md_preview "$dir/task.md"; fi
}

# One challenge: start it or read it.
screen_challenge() {
  local id="$1" dir
  dir=$(challenge_dir "$id") || return 0
  load_challenge "$dir"
  local title="$TITLE" disruptive="$DISRUPTIVE" missing
  missing=$(missing_requirements)
  APP_CUR_ID="$id"
  _ui_reset_inputs
  UI_TITLE="$title"; UI_STATUS_FN=_st_home; UI_PREVIEW_FN=_pv_current
  UI_HEADING="$id"
  UI_LABELS=("Start this challenge" "Read the full task" "" "Back to the list")
  UI_METAS=("" "" "" "")
  UI_COLORS=("$U_BOLD" "" "" "$U_DIM")
  while true; do
    ui_select || { (( UI_QUIT )) && return 1; return 0; }
    case "$UI_SEL" in
      0)
        if [[ -n "$missing" ]]; then ui_alert "This challenge needs: $missing" "Install it, or pick another challenge."; continue; fi
        if [[ "$disruptive" == true ]]; then
          ui_confirm "This challenge breaks part of the cluster on purpose." \
                     "Finishing with 'Clean up' repairs it. Start it?" || continue
        fi
        APP_AFTER=(practice_start "$id")
        APP_NOTE="${C_BOLD}Solve it here in the shell.${C_RESET} Type ${C_BOLD}lab${C_RESET} to check, get a hint or clean up."
        return 1 ;;
      1) ui_view "$title" _challenge_fulltext "$dir" ;;
      3) return 0 ;;
    esac
  done
}

_pv_current() { _challenge_preview "$APP_CUR_ID"; }

_challenge_fulltext() {
  load_challenge "$1"
  if [[ "$TYPE" == guided ]]; then
    render_md "$1/intro.md"
    local f; for f in "$1"/steps/[0-9]*.md; do echo; render_md "$f"; done
  else
    render_md "$1/task.md"
  fi
}

# ===================================================================== exam presets

APP_PRESETS=(
  "Standard CKA mock|cka||50|8-9 questions · 50 min"
  "CKA + troubleshooting|cka troubleshooting|9|50|9 questions · 50 min"
  "Quick sprint|cka|4|20|4 questions · 20 min"
  "Troubleshooting only|troubleshooting|6|30|6 tickets · 30 min"
)

screen_exam_presets() {
  _ui_reset_inputs
  UI_TITLE="Mock exam"; UI_STATUS_FN=_st_home; UI_PREVIEW_FN=_pv_preset
  UI_HEADING="Choose an exam"
  local p name tracks count minutes desc
  for p in "${APP_PRESETS[@]}"; do
    IFS='|' read -r name tracks count minutes desc <<< "$p"
    UI_LABELS+=("$name"); UI_METAS+=("$desc"); UI_COLORS+=("")
  done
  UI_LABELS+=("" "Replay a set by seed..." "" "Back"); UI_METAS+=("" "" "" ""); UI_COLORS+=("" "" "" "$U_DIM")
  local replay=$(( ${#APP_PRESETS[@]} + 1 )) back=$(( ${#APP_PRESETS[@]} + 3 ))
  while true; do
    ui_select || { (( UI_QUIT )) && return 1; return 0; }
    (( UI_SEL == back )) && return 0
    local seed=""
    p="${APP_PRESETS[0]}"
    if (( UI_SEL == replay )); then
      ui_prompt "Seed number (shown on every exam and report):" || continue
      seed="$UI_INPUT"
      [[ "$seed" =~ ^[0-9]+$ ]] || { ui_alert "A seed is a number, like 41686."; continue; }
    else
      p="${APP_PRESETS[$UI_SEL]}"
    fi
    IFS='|' read -r name tracks count minutes desc <<< "$p"
    ui_confirm "Start: $name${seed:+ (seed $seed)}" "" \
      "Setup takes 2-5 minutes, then the $minutes-minute clock starts." \
      "Make sure $(( minutes + 10 ))+ minutes remain in your session." || continue
    APP_AFTER=(exam_start --yes --minutes "$minutes" --track "$tracks")
    [[ -n "$count" ]] && APP_AFTER+=(--count "$count")
    [[ -n "$seed" ]] && APP_AFTER+=(--seed "$seed")
    APP_NOTE="Type ${C_BOLD}lab${C_RESET} any time to see your questions, the time left, flag or submit."
    return 1
  done
}

_pv_preset() {
  local n=${#APP_PRESETS[@]} name tracks count minutes desc
  if (( $1 < n )); then
    IFS='|' read -r name tracks count minutes desc <<< "${APP_PRESETS[$1]}"
    echo "# $name"
    echo "~ $desc"
    echo
    echo " Questions from: $tracks"
    echo " Time limit: $minutes minutes"
    echo " Pass mark: ${PASS_MARK}%"
    echo
    echo " At most one question breaks the cluster, and"
    echo " questions that would clash are never drawn"
    echo " together."
    echo
    echo "! Setup runs before the clock starts (2-5 min)."
  elif (( $1 == n + 1 )); then
    echo "# Replay a set"
    echo " Every exam shows a seed, for example 41686."
    echo " Enter it to get exactly the same questions:"
    echo " retry an exam, or race a friend on the same set."
  fi
}

# ===================================================================== exam running

screen_exam_running() {
  local count total_w dir n=0
  count=$(exam_count); total_w=$(exam_total_weight)
  APP_Q_DIRS=()
  _ui_reset_inputs
  UI_TITLE="Exam"; UI_STATUS_FN=_st_exam; UI_WATCH_FN=_watch_exam; UI_LIVE=1; UI_PREVIEW_FN=_pv_exam_q
  UI_HEADING="Pick a question to read it, then solve it in the shell"
  while read -r dir; do
    n=$(( n + 1 ))
    APP_Q_DIRS+=("$dir")
    load_challenge "$dir"
    local flag="  "
    grep -qx "$n" "$EXAM_DIR/flags" 2>/dev/null && flag="$SYM_FLAG "
    if setup_failed "$C_ID"; then
      UI_LABELS+=("Q$n $flag$TITLE"); UI_METAS+=("setup failed"); UI_COLORS+=("$U_DIM")
    else
      UI_LABELS+=("Q$n $flag$TITLE"); UI_METAS+=("$(( WEIGHT * 100 / total_w ))%"); UI_COLORS+=("$( [[ "$flag" == "  " ]] || echo "$U_YELLOW")")
    fi
  done < <(exam_questions)
  UI_LABELS+=("" "Submit and grade now" "Back to the shell")
  UI_METAS+=("" "" ""); UI_COLORS+=("" "$U_BOLD" "$U_DIM")
  UI_START=${APP_EXAM_SEL:-0}

  ui_select
  local rc=$?
  (( rc == 2 )) && return 0            # time ran out / graded: dispatcher shows the results
  (( rc == 0 )) || return 1
  APP_EXAM_SEL=$UI_SEL
  if (( UI_SEL < count )); then
    screen_exam_question $(( UI_SEL + 1 ))
    return $?
  elif (( UI_SEL == count + 1 )); then
    local flagged; flagged=$(grep -c . "$EXAM_DIR/flags" 2>/dev/null || true)
    exam_load
    ui_confirm "Submit with $(fmt_duration $(( END - $(date +%s) ))) left and grade now?" \
      "$( (( flagged > 0 )) && echo "You still have $flagged flagged question(s).")" || return 0
    ui_pause "Grading your exam" exam_finish manual
    return 0
  fi
  return 1
}

_pv_exam_q() {
  local dir="${APP_Q_DIRS[$1]:-}"
  [[ -n "$dir" ]] || {
    case "$1" in
      $(( ${#APP_Q_DIRS[@]} + 1 ))) echo "# Submit"; echo " Grade the exam now. You can't change answers"; echo " afterwards." ;;
      *) echo "# Back to the shell"; echo " Keep working. Type 'lab' to come back." ;;
    esac
    return
  }
  load_challenge "$dir"
  echo "# Question $(( $1 + 1 ))"
  echo "~ $DOMAIN $SYM_DOT ~$MINUTES min"
  grep -qx "$(( $1 + 1 ))" "$EXAM_DIR/flags" 2>/dev/null && echo "! $SYM_FLAG flagged for review"
  echo
  _md_preview "$dir/task.md"
}

screen_exam_question() {
  local q="$1"
  APP_CUR_Q=$q
  _ui_reset_inputs
  UI_TITLE="Exam $SYM_DOT Question $q"; UI_STATUS_FN=_st_exam; UI_WATCH_FN=_watch_exam; UI_LIVE=1; UI_PREVIEW_FN=_pv_cur_q
  UI_HEADING="Question $q"
  local flagtxt="Flag for review"
  grep -qx "$q" "$EXAM_DIR/flags" 2>/dev/null && flagtxt="Remove the flag"
  UI_LABELS=("Work on it now (shows it in the shell)" "Read the full question" "$flagtxt" "" "Back to the questions")
  UI_METAS=("" "" "" "" ""); UI_COLORS=("$U_BOLD" "" "$U_YELLOW" "" "$U_DIM")
  ui_select
  local rc=$?
  (( rc == 2 )) && return 0
  (( rc == 0 )) || { (( UI_QUIT )) && return 1; return 0; }
  case "$UI_SEL" in
    0) APP_AFTER=(exam_show_question "$q")
       APP_NOTE="Solve it here. Type ${C_BOLD}lab${C_RESET} for the question list, ${C_BOLD}lab q $(( q % $(exam_count) + 1 ))${C_RESET} for the next one."
       return 1 ;;
    1) ui_view "Question $q" exam_show_question "$q" ;;
    2) ( exam_flag "$q" ) >/dev/null 2>&1 ;;
  esac
  return 0
}

_pv_cur_q() { _pv_exam_q $(( APP_CUR_Q - 1 )); }

# ===================================================================== exam finished

screen_exam_finished() {
  local file="$EXAM_DIR/scores.tsv" num id title domain weight passed total status icon color
  [[ -f "$file" ]] || { ui_alert "No results found." "Run 'lab reset' to clean up."; return 1; }
  _report_totals "$file"
  local verdict="FAIL"; (( REPORT_PCT >= PASS_MARK )) && verdict="PASS"
  APP_R_IDS=(); APP_R_DIRS=()
  _ui_reset_inputs
  UI_TITLE="Exam results"; UI_PREVIEW_FN=_pv_result
  APP_RESULT_LINE="Score ${REPORT_PCT}%  $SYM_DOT  $verdict  (pass mark ${PASS_MARK}%)"
  UI_STATUS_FN=_st_result
  UI_HEADING="Pick a question to review it or practise it again"
  while IFS=$'\t' read -r num id title domain weight passed total status; do
    APP_R_IDS+=("$id"); APP_R_DIRS+=("$(exam_question_dir "$num")")
    if [[ "$status" == excluded ]]; then icon="$SYM_TODO"; color="$U_DIM"
    elif (( total > 0 && passed == total )); then icon="$SYM_OK"; color="$U_GREEN"
    elif (( passed > 0 )); then icon="$SYM_PART"; color="$U_YELLOW"
    else icon="$SYM_FAIL"; color="$U_RED"; fi
    UI_LABELS+=("$icon Q$num $title"); UI_COLORS+=("$color")
    UI_METAS+=("$( [[ "$status" == excluded ]] && echo "excluded" || echo "$passed/$total checks")")
  done < "$file"
  local count=${#APP_R_IDS[@]}
  UI_LABELS+=("" "Full results report" "Start a new exam" "Reset (clean up the exam)" "Back to the shell")
  UI_METAS+=("" "" "" "" ""); UI_COLORS+=("" "" "$U_BOLD" "" "$U_DIM")
  UI_START=${APP_RES_SEL:-0}

  ui_select || { return 1; }
  APP_RES_SEL=$UI_SEL
  if (( UI_SEL < count )); then
    screen_result_question $(( UI_SEL + 1 ))
    return $?
  fi
  case $(( UI_SEL - count )) in
    1) ui_view "Exam results" _full_results ;;
    2) ui_confirm "Start a new exam?" "The current exam's resources are cleaned up first." \
         "Your results are kept in 'My progress'." || return 0
       ui_pause "Cleaning up the previous exam" exam_reset
       APP_RES_SEL=0
       screen_exam_presets || return 1 ;;
    3) ui_confirm "Clean up every resource the exam created?" "Your results are kept." || return 0
       ui_pause "Cleaning up the exam" exam_reset
       APP_RES_SEL=0 ;;
    4) return 1 ;;
  esac
  return 0
}

_st_result() { printf '%s' "$APP_RESULT_LINE"; }

_full_results() {
  print_report "$EXAM_DIR/scores.tsv"
  echo
  sed -n '/^## Failed checks/,$p' "$RESULTS_DIR/exam-$EXAM_ID.md" 2>/dev/null
}

_pv_result() {
  local count=${#APP_R_IDS[@]}
  if (( $1 >= count )); then
    case $(( $1 - count )) in
      1) echo "# Full results report"; echo " Scorecard plus every failed check."; echo; echo "~ Saved in $RESULTS_DIR/exam-$EXAM_ID.md" ;;
      2) echo "# Start a new exam"; echo " Cleans up this exam (results are kept) and"; echo " takes you to the exam choices." ;;
      3) echo "# Reset"; echo " Removes everything this exam created, so the"; echo " cluster is ready for practice or another exam." ;;
      4) echo "# Back to the shell" ;;
    esac
    return
  fi
  local id="${APP_R_IDS[$1]}" dir="${APP_R_DIRS[$1]}" res s d
  load_challenge "$dir"
  res="$EXAM_DIR/grade/$id.tsv"
  echo "# Q$(( $1 + 1 )) $SYM_DOT $TITLE"
  echo "~ $DOMAIN $SYM_DOT weight $WEIGHT"
  echo
  echo " Your checks:"
  if [[ -s "$res" ]]; then
    while IFS=$'\t' read -r s d; do
      if [[ "$s" == PASS ]]; then echo "+ $SYM_OK $d"; else echo "- $SYM_FAIL $d"; fi
    done < "$res"
  else
    echo "~ not graded"
  fi
  echo
  echo "* Enter: see the solution, or practise it again"
}

screen_result_question() {
  local q="$1" idx=$(( $1 - 1 ))
  APP_CUR_R=$idx
  local dir="${APP_R_DIRS[$idx]}"
  load_challenge "$dir"
  local title="$TITLE"
  _ui_reset_inputs
  UI_TITLE="Exam results $SYM_DOT Q$q"; UI_STATUS_FN=_st_result; UI_PREVIEW_FN=_pv_cur_r
  UI_HEADING="Q$q $SYM_DOT $title"
  UI_LABELS=("Review: question, my checks and the solution" "Practise this question again" "" "Back to the results")
  UI_METAS=("" "" "" ""); UI_COLORS=("$U_BOLD" "$U_GREEN" "" "$U_DIM")
  while true; do
    ui_select || { (( UI_QUIT )) && return 1; return 0; }
    case "$UI_SEL" in
      0) ui_view "Q$q $SYM_DOT $title" _review_text "$dir" "$EXAM_DIR/grade/$C_ID.tsv" ;;
      1) ui_confirm "Practise \"$title\" on its own?" "" \
           "The exam environment is cleaned up first (your results are kept)," \
           "then this question is set up fresh with hints and the solution." || continue
         APP_AFTER=(exam_retry "$q")
         APP_NOTE="${C_BOLD}Practise it here.${C_RESET} Type ${C_BOLD}lab${C_RESET} to check, get a hint or see the solution."
         return 1 ;;
      3) return 0 ;;
    esac
  done
}

_pv_cur_r() { _pv_result "$APP_CUR_R"; }

_review_text() {
  local dir="$1" res="$2" s d
  render_md "$dir/task.md"
  echo; echo "${C_BOLD}Your checks${C_RESET}"
  if [[ -s "$res" ]]; then
    while IFS=$'\t' read -r s d; do
      if [[ "$s" == PASS ]]; then echo "  ${C_GREEN}✔${C_RESET} $d"; else echo "  ${C_RED}✘${C_RESET} $d"; fi
    done < "$res"
  else
    echo "  (not graded)"
  fi
  echo
  render_md "$dir/solution.md"
}

# ===================================================================== practising

screen_practice() {
  local dir
  dir=$(challenge_dir "$P_ID") || { rm -f "$PRACTICE_ENV"; return 0; }
  load_challenge "$dir"
  local title="$TITLE" type="$TYPE" steps=0
  [[ "$type" == guided ]] && steps=$(guided_step_count)
  APP_CUR_ID="$P_ID"
  local -a acts=()
  _ui_reset_inputs
  UI_TITLE="Practising"; UI_STATUS_FN=_st_practice; UI_PREVIEW_FN=_pv_practice
  _add() { UI_LABELS+=("$1"); UI_METAS+=("$2"); UI_COLORS+=("${3:-}"); acts+=("$4"); }
  if [[ "$type" == guided ]]; then
    UI_HEADING="$title   $SYM_DOT   step $P_STEP of $steps"
    _add "Read the current step"       "step $P_STEP/$steps" ""        task
    _add "Check this step"             "" "$U_BOLD"                    check
    _add "Show the answer for this step" "" ""                         solution
    _add "Jump to another step"        "" ""                           step
  else
    UI_HEADING="$title"
    _add "Read the task"               "" ""                           task
    _add "Check my work"               "" "$U_BOLD"                    check
    _add "Get a hint"                  "" ""                           hint
    _add "Show the solution"           "" ""                           solution
  fi
  _add "" "" "" ""
  _add "Restart from scratch"          "" ""                           restart
  _add "Finish and clean up"           "" "$U_GREEN"                   cleanup
  _add "" "" "" ""
  _add "Back to the shell"             "" "$U_DIM"                     shell
  APP_PRACTICE_ACTS=("${acts[@]}")
  UI_START=${APP_PRACTICE_SEL:-1}

  ui_select || return 1
  APP_PRACTICE_SEL=$UI_SEL
  case "${APP_PRACTICE_ACTS[$UI_SEL]}" in
    task) ui_view "$title" practice_task ;;
    check) ui_view "Checking: $title" practice_check ;;
    hint) ui_view "Hint" practice_hint ;;
    solution)
      if [[ "$type" == guided ]] || ui_confirm "Show the full solution?" "Tip: a hint teaches more. Show it anyway?"; then
        ui_view "Solution: $title" practice_solution
      fi ;;
    step) screen_pick_step "$steps" ;;
    restart)
      ui_confirm "Restart \"$title\" from scratch?" "Everything you changed is removed and set up again." || return 0
      ui_pause "Restarting $title" practice_restart ;;
    cleanup)
      ui_confirm "Finish \"$title\" and clean up?" || return 0
      ui_pause "Cleaning up $title" practice_cleanup
      APP_PRACTICE_SEL=1 ;;
    shell) return 1 ;;
  esac
  return 0
}

_st_practice() {
  if progress_solved "$APP_CUR_ID"; then printf '%s solved  %s  %s' "$SYM_OK" "$SYM_DOT" "$APP_CUR_ID"
  else printf 'practising  %s  %s' "$SYM_DOT" "$APP_CUR_ID"; fi
}

_pv_practice() {
  local dir
  dir=$(challenge_dir "$APP_CUR_ID") || return
  load_challenge "$dir"
  case "${APP_PRACTICE_ACTS[$1]}" in
    task|check|solution|step)
      if [[ "$TYPE" == guided ]]; then
        practice_load
        echo "# Step $P_STEP of $(guided_step_count)"
        echo
        _md_preview "$(guided_step_file "$P_STEP")"
      else
        echo "# $TITLE"
        echo "~ $DOMAIN $SYM_DOT $(_level_label "$DIFFICULTY") $SYM_DOT ~$MINUTES min"
        echo
        _md_preview "$dir/task.md"
      fi ;;
    hint) echo "# Hints"; echo " One small nudge at a time. Each time you choose"; echo " this you get the next hint." ;;
    restart) echo "# Restart from scratch"; echo " Cleans up and sets the challenge up again,"; echo " in case you got it into a messy state." ;;
    cleanup) echo "# Finish"; echo " Removes everything this challenge created."; echo " Do this before starting something else." ;;
    shell) echo "# Back to the shell"; echo " Keep working with kubectl. Type 'lab' to"; echo " come back to this menu." ;;
  esac
}

screen_pick_step() {
  local steps="$1" i f
  local -a labels=() metas=()
  i=0
  while read -r f; do
    i=$(( i + 1 ))
    labels+=("Step $i  $(sed -n 's/^# //p' "$f" | head -1)"); metas+=("")
  done < <(guided_steps)
  _ui_reset_inputs
  UI_TITLE="Jump to a step"; UI_STATUS_FN=_st_practice
  UI_LABELS=("${labels[@]}"); UI_METAS=("${metas[@]}")
  practice_load; UI_START=$(( P_STEP - 1 ))
  ui_select || return 0
  ( practice_step $(( UI_SEL + 1 )) ) >/dev/null 2>&1
  ui_view "Step $(( UI_SEL + 1 ))" practice_task
}
