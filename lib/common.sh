#!/usr/bin/env bash
# Shared paths, colours and logging for the lab engine.

KA_ROOT="${KA_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
KA_LIB="$KA_ROOT/lib"
KA_HOME="${KA_HOME:-$HOME/.kubeacademy}"
CHALLENGES_DIR="$KA_ROOT/challenges"
RESULTS_DIR="$KA_HOME/results"
EXAM_DIR="$KA_HOME/exam"
STATE_ROOT="$KA_HOME/state"
export KA_ROOT KA_LIB KA_HOME

mkdir -p "$RESULTS_DIR" "$STATE_ROOT"

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_RED=$'\033[0;31m'; C_GREEN=$'\033[0;32m'; C_YELLOW=$'\033[1;33m'
  C_BLUE=$'\033[0;34m'; C_CYAN=$'\033[0;36m'; C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'; C_RESET=$'\033[0m'
else
  C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_CYAN=""; C_BOLD=""; C_DIM=""; C_RESET=""
fi
# Challenge scripts run as child processes and use the same colours.
export C_RED C_GREEN C_YELLOW C_BLUE C_CYAN C_BOLD C_DIM C_RESET

info()  { printf '%s==>%s %s\n' "$C_CYAN" "$C_RESET" "$*"; }
ok()    { printf '%s✔%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn()  { printf '%s!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
err()   { printf '%s✘%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; }
die()   { err "$*"; exit 1; }

header() {
  local line
  line=$(printf '%*s' 60 '' | tr ' ' '=')
  printf '\n%s%s%s\n%s %s%s\n%s%s%s\n' "$C_CYAN" "$line" "$C_RESET" "$C_BOLD" "$*" "$C_RESET" "$C_CYAN" "$line" "$C_RESET"
}

# Print a markdown file for the terminal: headings, **bold** and `code` styled (markers removed),
# code blocks indented, node names filled in. Stops at "<!-- solution -->".
render_md() { _md_term "$1" before; }

# Print only the part of a markdown file after "<!-- solution -->" (guided step answers).
render_md_after() { _md_term "$1" after; }

_md_term() {
  local file="$1" part="$2"
  [[ -f "$file" ]] || return 1
  fill_placeholders "$file" |
    awk -v part="$part" -v b="$C_BOLD" -v c="$C_CYAN" -v y="$C_YELLOW" -v d="$C_DIM" -v r="$C_RESET" '
      function inline(s) {
        while (match(s, /\*\*[^*]+\*\*/)) s = substr(s, 1, RSTART-1) b substr(s, RSTART+2, RLENGTH-4) r substr(s, RSTART+RLENGTH)
        while (match(s, /`[^`]+`/))        s = substr(s, 1, RSTART-1) c substr(s, RSTART+1, RLENGTH-2) r substr(s, RSTART+RLENGTH)
        while (match(s, /\[[^]]+\]\([^)]+\)/)) {
          t = substr(s, RSTART, RLENGTH); split(t, a, "](")
          s = substr(s, 1, RSTART-1) substr(a[1], 2) " (" substr(a[2], 1, length(a[2])-1) ")" substr(s, RSTART+RLENGTH)
        }
        return s
      }
      /^<!-- solution -->/ { if (part == "before") exit; started = 1; next }
      part == "after" && !started { next }
      # GitHub-only markup: callouts become labels; html, badges and blockquote marks are dropped.
      /^> \[!TIP\]/       { print y "Tip" r; next }
      /^> \[!NOTE\]/      { print c "Note" r; next }
      /^> \[!IMPORTANT\]/ { print b "Important" r; next }
      /^> \[!WARNING\]/   { print y "Warning" r; next }
      /^> \[!CAUTION\]/   { print y "Caution" r; next }
      /^ *<\/?[a-z]/ || /^!\[/ { next }
      { sub(/^> ?/, "") }
      /^```/ { incode = !incode; next }
      incode { print "    " y $0 r; next }
      /^#+ / { sub(/^#+ /, ""); print b c inline($0) r; next }
      { print inline($0) }
    '
}

# Challenge id for a file inside challenges/<track>/<id>/..., or empty.
file_challenge_id() {
  local rel="${1#"$CHALLENGES_DIR"/}"
  [[ "$rel" == "$1" ]] && return 0
  rel="${rel#*/}"
  echo "${rel%%/*}"
}

# Print a file with {{KEY}} placeholders filled in (node names + the challenge's variant).
fill_placeholders() {
  local file="$1"
  KA_PAIRS="$(challenge_placeholders "$(file_challenge_id "$file")" 2>/dev/null)" awk '
    BEGIN { n = split(ENVIRON["KA_PAIRS"], lines, "\n"); for (i = 1; i <= n; i++) { t = index(lines[i], "\t"); if (t) { k[i] = "{{" substr(lines[i], 1, t-1) "}}"; v[i] = substr(lines[i], t+1) } } }
    {
      for (i = 1; i <= n; i++) {
        if (!(i in k)) continue
        out = ""; s = $0
        while ((p = index(s, k[i])) > 0) { out = out substr(s, 1, p-1) v[i]; s = substr(s, p + length(k[i])) }
        $0 = out s
      }
      print
    }' "$file"
}

# Grey one-line command reminders:  cmd_hints "lab check" "check your work" "lab hint" "a nudge" ...
cmd_hints() {
  local out="" sep=""
  while [[ $# -ge 2 ]]; do
    out+="$sep$C_RESET$1$C_DIM → $2"
    sep="$C_RESET$C_DIM  ·  $C_RESET"
    shift 2
  done
  printf '%s%s%s\n' "$C_DIM" "$(printf '%*s' 60 '' | tr ' ' '-')" "$C_RESET"
  printf '  %s%s%s\n' "$C_DIM" "$out" "$C_RESET"
}

# trunc <text> <width>: shorten with an ellipsis so columns stay aligned.
trunc() {
  local text="$1" width="$2"
  if (( ${#text} > width )); then printf '%s...' "${text:0:$(( width - 3 ))}"; else printf '%s' "$text"; fi
}

fmt_duration() {
  local s=$1 sign=""
  (( s < 0 )) && { sign="-"; s=$(( -s )); }
  printf '%s%02d:%02d' "$sign" $(( s / 60 )) $(( s % 60 ))
}

require_bash4() {
  if (( BASH_VERSINFO[0] < 4 )); then
    die "bash 4+ is required (found $BASH_VERSION). On macOS: brew install bash"
  fi
}
