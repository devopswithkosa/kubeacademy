#!/usr/bin/env bash
# Random exam selection.
#
# Rules applied while walking a shuffled candidate list:
#   - only challenges with EXAM=true in the requested tracks, whose REQUIRES are installed
#   - at most one challenge per GROUP (groups mark challenges that interfere with each other)
#   - at most one DISRUPTIVE challenge (breaks the control plane or a node)
#   - at most MAX_PER_DOMAIN challenges from the same DOMAIN, so topics stay mixed

MAX_PER_DOMAIN="${MAX_PER_DOMAIN:-3}"

# Fisher-Yates shuffle of stdin lines using bash's seeded RANDOM.
seeded_shuffle() {
  local seed="$1" i j tmp
  local -a lines
  mapfile -t lines
  RANDOM=$seed
  for (( i = ${#lines[@]} - 1; i > 0; i-- )); do
    j=$(( RANDOM % (i + 1) ))
    tmp="${lines[i]}"; lines[i]="${lines[j]}"; lines[j]="$tmp"
  done
  printf '%s\n' "${lines[@]}"
}

# pick_questions <count> <seed> <tracks...>  -> prints chosen challenge dirs, one per line
pick_questions() {
  local count="$1" seed="$2"; shift 2
  local tracks=" $* " dir
  local -a candidates=()
  local -A used_group=() domain_count=()
  local disruptive=0 picked=0

  while read -r dir; do
    [[ -n "$dir" ]] || continue
    load_challenge "$dir"
    [[ "$EXAM" == true && "$TYPE" == task ]] || continue
    [[ "$tracks" == *" $C_TRACK "* ]] || continue
    [[ -z "$(missing_requirements)" ]] || continue
    candidates+=("$dir")
  done < <(challenge_dirs)

  while read -r dir; do
    [[ -n "$dir" ]] || continue
    (( picked >= count )) && break
    load_challenge "$dir"
    if [[ -n "$GROUP" && -n "${used_group[$GROUP]:-}" ]]; then continue; fi
    if [[ "$DISRUPTIVE" == true ]] && (( disruptive >= 1 )); then continue; fi
    if (( ${domain_count[$DOMAIN]:-0} >= MAX_PER_DOMAIN )); then continue; fi

    [[ -n "$GROUP" ]] && used_group[$GROUP]=1
    [[ "$DISRUPTIVE" == true ]] && disruptive=$(( disruptive + 1 ))
    domain_count[$DOMAIN]=$(( ${domain_count[$DOMAIN]:-0} + 1 ))
    picked=$(( picked + 1 ))
    echo "$dir"
  done < <(printf '%s\n' "${candidates[@]}" | seeded_shuffle "$seed")
}
