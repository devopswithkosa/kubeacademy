#!/usr/bin/env bash
# Remembers which challenges have been solved (practice check passed, or full marks in an exam).
# $KA_HOME/progress.tsv:  id <TAB> date <TAB> how

PROGRESS_FILE="$KA_HOME/progress.tsv"
declare -A PROG_SOLVED=()
PROG_LOADED=""

_progress_load() {
  [[ -n "$PROG_LOADED" ]] && return 0
  PROG_LOADED=1
  local id _rest
  [[ -f "$PROGRESS_FILE" ]] || return 0
  while IFS=$'\t' read -r id _rest; do
    [[ -n "$id" ]] && PROG_SOLVED[$id]=1
  done < "$PROGRESS_FILE"
}

progress_mark() {
  local id="$1" how="${2:-practice}"
  progress_solved "$id" && return 0
  printf '%s\t%s\t%s\n' "$id" "$(date +%F)" "$how" >> "$PROGRESS_FILE"
  PROG_SOLVED[$id]=1
}

progress_solved() {
  _progress_load
  [[ -n "${PROG_SOLVED[$1]:-}" ]]
}

# progress_track <track>  -> sets PROG_DONE and PROG_TOTAL
progress_track() {
  local track="$1" conf id
  _progress_load
  PROG_DONE=0; PROG_TOTAL=0
  for conf in "$CHALLENGES_DIR/$track"/*/challenge.conf; do
    [[ -f "$conf" ]] || continue
    id="${conf%/challenge.conf}"; id="${id##*/}"
    PROG_TOTAL=$(( PROG_TOTAL + 1 ))
    [[ -n "${PROG_SOLVED[$id]:-}" ]] && PROG_DONE=$(( PROG_DONE + 1 ))
  done
  return 0
}

progress_all() {
  local done=0 total=0 track
  for track in "$CHALLENGES_DIR"/*/; do
    track="${track%/}"; progress_track "${track##*/}"
    done=$(( done + PROG_DONE )); total=$(( total + PROG_TOTAL ))
  done
  PROG_DONE=$done; PROG_TOTAL=$total
}

progress_report() {
  local track
  header "My progress"
  for track in "$CHALLENGES_DIR"/*/; do
    track="${track%/}"; track="${track##*/}"
    progress_track "$track"
    (( PROG_TOTAL )) || continue
    local pct=$(( PROG_DONE * 100 / PROG_TOTAL )) bar
    bar=$(printf '%*s' $(( pct / 5 )) '' | tr ' ' '#')
    printf '  %-16s %3d/%-3d %3d%%  [%-20s]\n' "$track" "$PROG_DONE" "$PROG_TOTAL" "$pct" "$bar"
  done
  local -a files
  mapfile -t files < <(ls -1 "$RESULTS_DIR"/exam-*.tsv 2>/dev/null)
  if (( ${#files[@]} )); then
    echo
    echo "  ${C_BOLD}All exams combined${C_RESET} (${#files[@]})"
    print_domain_report "${files[@]}"
  fi
  echo
  exam_history
}
