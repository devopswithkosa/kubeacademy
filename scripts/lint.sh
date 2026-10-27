#!/usr/bin/env bash
# Structural checks for every challenge. Runs without a cluster (used in CI).
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export KA_ROOT="$ROOT" KA_HOME="${TMPDIR:-/tmp}/ka-lint-home"
source "$ROOT/lib/common.sh"
source "$ROOT/lib/registry.sh"

errors=0
fail() { err "$1: $2"; errors=$(( errors + 1 )); }

DOMAINS=" troubleshooting architecture networking workloads storage security operations general "
LEVELS=" easy medium hard "
declare -A seen=()
missing_solve=()
RESERVED="PATH HOME USER SHELL PWD TERM LANG LC_ALL TITLE DOMAIN DIFFICULTY WEIGHT MINUTES TAGS EXAM GROUP DISRUPTIVE REQUIRES TYPE VIDEO AUTHOR KEY"

for f in "$ROOT"/lib/*.sh "$ROOT"/scripts/*.sh "$ROOT"/lab; do
  bash -n "$f" 2>/dev/null || fail "$(basename "$f")" "bash syntax error"
done

count=0
while read -r dir; do
  count=$(( count + 1 ))
  id=$(basename "$dir")
  [[ -z "${seen[$id]:-}" ]] || fail "$id" "duplicate id (also in ${seen[$id]})"
  seen[$id]="$dir"
  [[ "$id" =~ ^[a-z0-9][a-z0-9-]*$ ]] || fail "$id" "id must be lowercase-dashed"

  if ! ( load_challenge "$dir" ) 2>/dev/null; then fail "$id" "challenge.conf does not parse"; continue; fi
  load_challenge "$dir"
  [[ "$DOMAINS" == *" $DOMAIN "* ]] || fail "$id" "unknown DOMAIN '$DOMAIN'"
  [[ "$LEVELS" == *" $DIFFICULTY "* ]] || fail "$id" "unknown DIFFICULTY '$DIFFICULTY'"
  [[ "$WEIGHT" =~ ^[0-9]+$ && "$WEIGHT" -gt 0 ]] || fail "$id" "WEIGHT must be a positive integer"
  [[ "$EXAM" == true || "$EXAM" == false ]] || fail "$id" "EXAM must be true or false"
  [[ "$DISRUPTIVE" == true || "$DISRUPTIVE" == false ]] || fail "$id" "DISRUPTIVE must be true or false"

  if [[ "$TYPE" == guided ]]; then
    [[ "$EXAM" == false ]] || fail "$id" "guided challenges cannot be exam-eligible"
    [[ -f "$dir/intro.md" ]] || fail "$id" "missing intro.md"
    steps=$(ls -1 "$dir"/steps/[0-9]*.md 2>/dev/null | wc -l)
    (( steps > 0 )) || fail "$id" "guided challenge has no steps/NN-*.md"
    for step in "$dir"/steps/[0-9]*.md; do
      [[ -f "$step" ]] || continue
      [[ -f "${step%.md}.check.sh" ]] || fail "$id" "missing check for $(basename "$step")"
      grep -q '^<!-- solution -->' "$step" || fail "$id" "$(basename "$step") has no <!-- solution --> section"
    done
  else
    for req in task.md setup.sh validate.sh cleanup.sh solution.md; do
      [[ -s "$dir/$req" ]] || fail "$id" "missing $req"
    done
    grep -q 'checks_done' "$dir/validate.sh" 2>/dev/null || fail "$id" "validate.sh must end with checks_done"
  fi
  [[ "$DISRUPTIVE" == true && ! -f "$dir/restore.sh" ]] && fail "$id" "DISRUPTIVE challenges need restore.sh"

  # Variants: vars.sh must run without a cluster and define every {{NAME}} the text uses.
  defined=" WORKER CONTROLPLANE "
  if [[ -f "$dir/vars.sh" ]]; then
    if out=$(KA_LIB="$ROOT/lib" KA_SEED=1 bash "$dir/vars.sh" 2>&1); then
      while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        if [[ "$line" =~ ^([A-Z][A-Z0-9_]*)= ]]; then
          name="${BASH_REMATCH[1]}"
          case " $RESERVED " in *" $name "*) fail "$id" "vars.sh: '$name' is reserved, pick another name" ;; esac
          defined+="$name "
        else
          fail "$id" "vars.sh printed a line that isn't NAME=value: ${line:0:40}"
        fi
      done <<< "$out"
    else
      fail "$id" "vars.sh fails: ${out:0:80}"
    fi
  fi
  while read -r ph; do
    [[ "$defined" == *" $ph "* ]] || fail "$id" "{{$ph}} is used but not defined in vars.sh"
  done < <(grep -rhoE '\{\{[A-Z][A-Z0-9_]*\}\}' "$dir" --include='*.md' | tr -d '{}' | sort -u)

  # Reference solutions (checked on a cluster by `lab selftest --solve`).
  if [[ "$TYPE" == guided ]]; then
    for step in "$dir"/steps/[0-9]*.md; do
      [[ -f "${step%.md}.solve.sh" ]] || missing_solve+=("$id/${step##*/}")
    done
  elif [[ "$EXAM" == true && ! -f "$dir/solve.sh" ]]; then
    missing_solve+=("$id")
  fi

  while read -r sh; do
    bash -n "$sh" 2>/dev/null || fail "$id" "syntax error in ${sh#$dir/}"
    grep -q 'KA_LIB' "$sh" || fail "$id" "${sh#$dir/} should source \$KA_LIB/k8s.sh or checks.sh"
  done < <(find "$dir" -name '*.sh' -type f)

  if command -v shellcheck >/dev/null 2>&1; then
    shellcheck -S error -x $(find "$dir" -name '*.sh') >/dev/null 2>&1 || fail "$id" "shellcheck errors"
  fi
done < <(challenge_dirs)

if (( ${#missing_solve[@]} )); then
  if [[ "${1:-}" == --strict ]]; then
    for m in "${missing_solve[@]}"; do fail "$m" "missing reference solution (solve.sh)"; done
  else
    warn "${#missing_solve[@]} reference solution(s) missing (run 'lab lint --strict' to list them)"
  fi
fi

echo
if (( errors == 0 )); then
  ok "$count challenges look good"
else
  err "$errors problem(s) across $count challenges"
  exit 1
fi
