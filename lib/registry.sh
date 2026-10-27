#!/usr/bin/env bash
# Challenge discovery. A challenge is any challenges/<track>/<id>/ folder containing challenge.conf.

# All challenge directories, sorted by track then id (globs are already sorted).
challenge_dirs() {
  local conf
  for conf in "$CHALLENGES_DIR"/*/*/challenge.conf; do
    [[ -f "$conf" ]] && printf '%s\n' "${conf%/challenge.conf}"
  done
}

# Resolve an id (or the number shown by `lab list`) to its directory.
challenge_dir() {
  local ref="$1" d
  if [[ "$ref" =~ ^[0-9]+$ ]]; then
    challenge_dirs | sed -n "${ref}p"
    return
  fi
  for d in "$CHALLENGES_DIR"/*/"$ref"; do
    [[ -f "$d/challenge.conf" ]] && { echo "$d"; return 0; }
  done
  return 1
}

# Load challenge.conf into the current shell with defaults for anything unset.
load_challenge() {
  local dir="$1"
  TITLE=""; DOMAIN="general"; DIFFICULTY="medium"; WEIGHT=5; MINUTES=5
  TAGS=""; EXAM=false; GROUP=""; DISRUPTIVE=false; REQUIRES=""; TYPE=task
  VIDEO=""; AUTHOR=""
  # shellcheck source=/dev/null
  source "$dir/challenge.conf"
  dir="${dir%/}"
  C_DIR="$dir"
  C_ID="${dir##*/}"
  C_TRACK="${dir%/*}"; C_TRACK="${C_TRACK##*/}"
  [[ -z "$TITLE" ]] && TITLE="$C_ID"
  return 0
}

# Space-separated list of required commands that are missing.
missing_requirements() {
  local cmd missing=""
  for cmd in $REQUIRES; do
    command -v "$cmd" >/dev/null 2>&1 || missing+="$cmd "
  done
  echo "${missing% }"
}

# ----------------------------------------------------------------- variants
# A challenge's optional vars.sh picks names/values for one variant. The chosen values live in
# $STATE_ROOT/<id>/vars.env from setup until cleanup.

challenge_vars_file() { echo "$STATE_ROOT/${1##*/}/vars.env"; }

# challenge_vars_generate <dir> [seed]  -> writes vars.env (no-op without vars.sh)
challenge_vars_generate() {
  local dir="${1%/}" seed="${2:-}" id file
  id="${dir##*/}"
  [[ -f "$dir/vars.sh" ]] || return 0
  file=$(challenge_vars_file "$id")
  mkdir -p "${file%/*}"
  if ! KA_SEED="${seed:-$(( $(date +%s) % 30000 + RANDOM ))}" bash "$dir/vars.sh" > "$file.tmp" 2>/dev/null; then
    rm -f "$file.tmp"; return 1
  fi
  mv "$file.tmp" "$file"
}

# Print "KEY<TAB>value" pairs used to fill {{KEY}} placeholders for a challenge's files:
# node names, plus the active variant (or a sample variant when none is active).
challenge_placeholders() {
  local id="$1" file
  printf 'WORKER\t%s\n' "$(ka_worker 2>/dev/null || echo node01)"
  printf 'CONTROLPLANE\t%s\n' "$(ka_controlplane 2>/dev/null || echo controlplane)"
  [[ -n "$id" ]] || return 0
  file=$(challenge_vars_file "$id")
  if [[ ! -f "$file" ]]; then
    local dir
    dir=$(challenge_dir "$id" 2>/dev/null) || return 0
    [[ -f "$dir/vars.sh" ]] || return 0
    # Preview: a fixed sample variant, so browsing shows real-looking values.
    KA_SEED=1 bash "$dir/vars.sh" 2>/dev/null | _vars_pairs
    return 0
  fi
  _vars_pairs < "$file"
}

# stdin: NAME=%q lines -> stdout: NAME<TAB>value
_vars_pairs() {
  local line name
  while IFS= read -r line; do
    [[ "$line" =~ ^([A-Z][A-Z0-9_]*)= ]] || continue
    name="${BASH_REMATCH[1]}"
    eval "local _v=${line#*=}"
    printf '%s\t%s\n' "$name" "$_v"
  done
}

# Run a command with a challenge's environment: KA_STATE, CHALLENGE_DIR and its variant values.
# with_challenge_env <dir> <command...>
with_challenge_env() {
  local dir="${1%/}"; shift
  local id="${dir##*/}"
  (
    export KA_STATE="$STATE_ROOT/$id" CHALLENGE_DIR="$dir"
    local vf; vf=$(challenge_vars_file "$id")
    if [[ -f "$vf" ]]; then set -a; source "$vf"; set +a; fi
    "$@"
  )
}

# Run one of a challenge's scripts with the engine environment.
# run_challenge_script <dir> <script> [args...]
run_challenge_script() {
  local dir="$1" script="$2"; shift 2
  [[ -f "$dir/$script" ]] || return 0
  with_challenge_env "$dir" bash "$dir/$script" "$@"
}
