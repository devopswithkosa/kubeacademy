#!/usr/bin/env bash
# Full-screen terminal UI widgets in pure bash (ANSI escapes, no dependencies).
#
#   ui_enter / ui_leave          switch to / from the alternate screen
#   ui_select                    list with a preview pane; see the UI_* inputs below
#   ui_confirm <question>        Yes/No dialog
#   ui_prompt <label> [default]  single-line text input -> UI_INPUT
#   ui_view <title> <cmd...>     run a command and page its output (less -R)
#   ui_pause <title> <cmd...>    run a command in the plain terminal, then wait for a key

# --------------------------------------------------------------- look & feel

if [[ "$(locale charmap 2>/dev/null)" == UTF-8 && -z "${KA_ASCII:-}" ]]; then
  SYM_LOGO="☸"; SYM_SEL="▸"; SYM_OK="✔"; SYM_TODO="○"; SYM_FAIL="✘"; SYM_PART="◐"
  SYM_FLAG="⚑"; SYM_VBAR="│"; SYM_HBAR="─"; SYM_DOT="·"; SYM_UP="↑"; SYM_DOWN="↓"
  SYM_ENTER="⏎"; SYM_LEFT="←"; SYM_CLOCK="⏱"; SYM_MORE="…"
else
  SYM_LOGO="*"; SYM_SEL=">"; SYM_OK="+"; SYM_TODO="o"; SYM_FAIL="x"; SYM_PART="~"
  SYM_FLAG="!"; SYM_VBAR="|"; SYM_HBAR="-"; SYM_DOT="-"; SYM_UP="Up"; SYM_DOWN="Dn"
  SYM_ENTER="Enter"; SYM_LEFT="Left"; SYM_CLOCK="T"; SYM_MORE="..."
fi

E=$'\e'
U_RESET="$E[0m"; U_BOLD="$E[1m"; U_DIM="$E[38;5;245m"
U_HEAD="$E[48;5;24m$E[38;5;255m$E[1m"; U_HEAD_DIM="$E[48;5;24m$E[38;5;152m"
U_SEL="$E[48;5;31m$E[38;5;255m$E[1m"; U_ACCENT="$E[38;5;45m"; U_BORDER="$E[38;5;239m"
U_GREEN="$E[38;5;114m"; U_YELLOW="$E[38;5;221m"; U_RED="$E[38;5;203m"; U_PURPLE="$E[38;5;177m"
U_BOX="$E[48;5;236m$E[38;5;255m"; U_BTN="$E[48;5;239m$E[38;5;255m"; U_BTN_ON="$E[48;5;31m$E[38;5;255m$E[1m"

# --------------------------------------------------------------- terminal

UI_ACTIVE=0
UI_STTY=""

ui_enter() {
  (( UI_ACTIVE )) && return 0
  UI_STTY=$(stty -g 2>/dev/null)
  stty -echo 2>/dev/null
  printf '%s' "$E[?1049h$E[?25l$E[H$E[2J"
  UI_ACTIVE=1
  trap 'ui_leave' EXIT
  trap 'ui_leave; exit 130' INT TERM
}

ui_leave() {
  (( UI_ACTIVE )) || return 0
  printf '%s' "$E[0m$E[?25h$E[?1049l"
  [[ -n "$UI_STTY" ]] && stty "$UI_STTY" 2>/dev/null
  UI_ACTIVE=0
}

ui_size() {
  UI_COLS=$(tput cols 2>/dev/null || echo 100)
  UI_LINES=$(tput lines 2>/dev/null || echo 30)
  (( UI_COLS < 40 )) && UI_COLS=40
  (( UI_LINES < 12 )) && UI_LINES=12
}

# Read one key into KEY: UP DOWN LEFT RIGHT PGUP PGDN HOME END ENTER ESC BACKSPACE TAB TIMEOUT or the char.
ui_key() {
  local k rest
  KEY=""
  if ! IFS= read -rsn1 ${1:+-t "$1"} k; then KEY=TIMEOUT; return; fi
  case "$k" in
    "$E")
      IFS= read -rsn2 -t 0.02 rest || rest=""
      case "$rest" in
        "[A"|"OA") KEY=UP ;; "[B"|"OB") KEY=DOWN ;; "[C"|"OC") KEY=RIGHT ;; "[D"|"OD") KEY=LEFT ;;
        "[H"|"OH") KEY=HOME ;; "[F"|"OF") KEY=END ;;
        "[5") IFS= read -rsn1 -t 0.02 _; KEY=PGUP ;;
        "[6") IFS= read -rsn1 -t 0.02 _; KEY=PGDN ;;
        "[1"|"[4") IFS= read -rsn1 -t 0.02 _; [[ "$rest" == "[1" ]] && KEY=HOME || KEY=END ;;
        "") KEY=ESC ;;
        *) KEY=OTHER ;;
      esac ;;
    "") KEY=ENTER ;;
    $'\t') KEY=TAB ;;
    $'\x7f'|$'\b') KEY=BACKSPACE ;;
    *) KEY="$k" ;;
  esac
}

# Pad or cut plain text to exactly <width> columns.
ui_fit() {
  local s="$1" w="$2"
  if (( ${#s} > w )); then
    (( w > ${#SYM_MORE} )) && s="${s:0:$(( w - ${#SYM_MORE} ))}$SYM_MORE" || s="${s:0:w}"
  fi
  printf '%s%*s' "$s" $(( w - ${#s} )) ''
}

ui_repeat() { local s; printf -v s '%*s' "$2" ''; printf '%s' "${s// /$1}"; }

# Header and footer shared by every screen.
ui_frame_top() {
  local title="$1" status="$2" left right gap
  left=" $SYM_LOGO KubeAcademy  $SYM_DOT  $title"
  right="$status "
  gap=$(( UI_COLS - ${#left} - ${#right} ))
  (( gap < 1 )) && { right=""; gap=$(( UI_COLS - ${#left} )); }
  (( gap < 0 )) && { left=$(ui_fit "$left" "$UI_COLS"); gap=0; }
  UI_BUF+="$E[1;1H$U_HEAD$left$(printf '%*s' "$gap" '')$U_HEAD_DIM$right$U_RESET"
}

ui_frame_bottom() {
  local hints="$1"
  UI_BUF+="$E[$(( UI_LINES - 1 ));1H$U_BORDER$(ui_repeat "$SYM_HBAR" "$UI_COLS")$U_RESET"
  UI_BUF+="$E[${UI_LINES};1H$U_DIM$(ui_fit " $hints" "$UI_COLS")$U_RESET"
}

# Style a preview line by its prefix: "# " heading, "+ " green, "- " red, "! " yellow, "~ " dim, "* " purple.
ui_style_line() {
  local line="$1" w="$2" body
  case "$line" in
    "# "*) body="${line:2}"; printf '%s%s%s' "$U_BOLD$U_ACCENT" "$(ui_fit "$body" "$w")" "$U_RESET" ;;
    "+ "*) body="${line:2}"; printf '%s%s%s' "$U_GREEN" "$(ui_fit "$body" "$w")" "$U_RESET" ;;
    "- "*) body="${line:2}"; printf '%s%s%s' "$U_RED" "$(ui_fit "$body" "$w")" "$U_RESET" ;;
    "! "*) body="${line:2}"; printf '%s%s%s' "$U_YELLOW" "$(ui_fit "$body" "$w")" "$U_RESET" ;;
    "~ "*) body="${line:2}"; printf '%s%s%s' "$U_DIM" "$(ui_fit "$body" "$w")" "$U_RESET" ;;
    "* "*) body="${line:2}"; printf '%s%s%s' "$U_PURPLE" "$(ui_fit "$body" "$w")" "$U_RESET" ;;
    *) ui_fit "$line" "$w" ;;
  esac
}

# Word-wrap preview text, keeping each line's style prefix on its continuation lines.
ui_wrap() {
  local w="$1" line prefix body
  while IFS= read -r line; do
    prefix=""
    case "$line" in "# "*|"+ "*|"- "*|"! "*|"~ "*|"* "*) prefix="${line:0:2}"; body="${line:2}" ;; *) body="$line" ;; esac
    if [[ -z "$body" ]]; then echo "$prefix"; continue; fi
    while IFS= read -r part; do echo "$prefix$part"; done < <(printf '%s\n' "$body" | fold -s -w "$w")
  done
}

# --------------------------------------------------------------- list widget
#
# Inputs (globals):
#   UI_TITLE       screen title in the header
#   UI_STATUS_FN   function printing the header's right-hand status (re-run every second)
#   UI_HEADING     line above the list
#   UI_LABELS[]    item labels ("" makes a spacer row)
#   UI_METAS[]     right-aligned meta text per item
#   UI_COLORS[]    optional ANSI colour per item label
#   UI_PREVIEW_FN  function <index> printing preview lines for the right pane
#   UI_HINTS       footer text
#   UI_START       initially selected index
#   UI_WATCH_FN    optional; checked every second, ui_select returns 2 when it succeeds
#   UI_LIVE        set to redraw every second (live clocks)
# Output: UI_SEL (index), returns 1 on back/quit. UI_QUIT=1 when q was pressed.

ui_select() {
  local -a view=()
  local -A cache=()
  local i sel=0 top=0 filter="" filtering=0 n
  UI_QUIT=0
  _ui_rebuild_view() {
    view=()
    local f="${filter,,}"
    for i in "${!UI_LABELS[@]}"; do
      if [[ -z "$f" ]]; then view+=("$i")
      elif [[ -n "${UI_LABELS[$i]}" && "${UI_LABELS[$i],,} ${UI_METAS[$i],,}" == *"$f"* ]]; then view+=("$i"); fi
    done
  }
  _ui_rebuild_view
  for n in "${!view[@]}"; do [[ "${view[$n]}" == "${UI_START:-0}" ]] && sel=$n; done
  # never start on a spacer
  while (( sel < ${#view[@]} - 1 )) && [[ -z "${UI_LABELS[${view[$sel]}]}" ]]; do sel=$(( sel + 1 )); done

  local need=1 last_size="" size
  while true; do
    ui_size
    size="${UI_COLS}x${UI_LINES}"
    if (( ! need )) && [[ "$size" == "$last_size" ]]; then
      ui_key 1
      if [[ "$KEY" == TIMEOUT ]]; then
        [[ -n "${UI_WATCH_FN:-}" ]] && "$UI_WATCH_FN" && return 2
        [[ -n "${UI_LIVE:-}" ]] && need=1
        continue
      fi
      need=1
      _ui_handle_key
      case $? in 0) ;; 10) return 0 ;; *) return 1 ;; esac
      continue
    fi
    last_size="$size"; need=0
    local list_w panel_x panel_w body_top=4 body_h
    body_h=$(( UI_LINES - body_top - 2 ))
    if (( UI_COLS >= 90 )) && [[ -n "${UI_PREVIEW_FN:-}" ]]; then
      list_w=$(( UI_COLS * 46 / 100 )); (( list_w > 62 )) && list_w=62
      panel_x=$(( list_w + 4 )); panel_w=$(( UI_COLS - panel_x - 1 ))
    else
      list_w=$(( UI_COLS - 2 )); panel_w=0
    fi
    (( sel >= ${#view[@]} )) && sel=$(( ${#view[@]} - 1 ))
    (( sel < 0 )) && sel=0
    (( sel < top )) && top=$sel
    (( sel >= top + body_h )) && top=$(( sel - body_h + 1 ))

    UI_BUF="$E[H"
    ui_frame_top "$UI_TITLE" "$( [[ -n "${UI_STATUS_FN:-}" ]] && "$UI_STATUS_FN")"
    local heading="$UI_HEADING"
    (( filtering || ${#filter} )) && heading="Search: $filter$( (( filtering )) && echo "_")"
    UI_BUF+="$E[2;1H$E[K$E[3;1H$E[K$E[2;2H$U_BOLD$(ui_fit "$heading" $(( UI_COLS - 2 )))$U_RESET"

    # preview lines for the selected item
    local -a pv=()
    if (( panel_w > 0 && ${#view[@]} > 0 )); then
      local idx="${view[$sel]}"
      if [[ -z "${cache[$idx]+x}" ]]; then
        cache[$idx]="$("$UI_PREVIEW_FN" "$idx" 2>/dev/null | ui_wrap "$panel_w")"
      fi
      mapfile -t pv <<< "${cache[$idx]}"
    fi

    local row r idx label meta color mw lw text maxmeta=0
    for idx in "${view[@]}"; do (( ${#UI_METAS[$idx]} > maxmeta )) && maxmeta=${#UI_METAS[$idx]}; done
    for (( r = 0; r < body_h; r++ )); do
      row=$(( body_top + r ))
      UI_BUF+="$E[$row;1H$E[K"
      n=$(( top + r ))
      if (( n < ${#view[@]} )); then
        idx="${view[$n]}"; label="${UI_LABELS[$idx]}"; meta="${UI_METAS[$idx]:-}"; color="${UI_COLORS[$idx]:-}"
        mw=$maxmeta; lw=$(( list_w - mw - 4 )); (( lw < 8 )) && { meta=""; mw=0; lw=$(( list_w - 3 )); }
        if [[ -z "$label" ]]; then
          UI_BUF+=" $U_BORDER$(ui_repeat "$SYM_HBAR" $(( list_w - 1 )))$U_RESET"
        elif (( n == sel )); then
          text="$SYM_SEL $(ui_fit "$label" "$lw") $(printf '%*s' $(( mw - ${#meta} )) '')$meta "
          UI_BUF+=" $U_SEL$text$U_RESET"
        else
          UI_BUF+="   $color$(ui_fit "$label" "$lw")$U_RESET $U_DIM$(printf '%*s' $(( mw - ${#meta} )) '')$meta$U_RESET "
        fi
      elif (( n == 0 && ${#view[@]} == 0 )); then
        UI_BUF+="   ${U_DIM}nothing matches \"$filter\"$U_RESET"
      fi
      if (( panel_w > 0 )); then
        UI_BUF+="$E[$row;$(( panel_x - 2 ))H$U_BORDER$SYM_VBAR$U_RESET "
        (( r < ${#pv[@]} )) && UI_BUF+="$(ui_style_line "${pv[$r]}" "$panel_w")"
      fi
    done
    local scroll=""
    (( ${#view[@]} > body_h )) && scroll="  $SYM_DOT  $(( sel + 1 ))/${#view[@]}"
    ui_frame_bottom "${UI_HINTS:-$SYM_UP$SYM_DOWN move  $SYM_DOT  $SYM_ENTER select  $SYM_DOT  Esc/$SYM_LEFT back  $SYM_DOT  / search  $SYM_DOT  q quit}$scroll"
    printf '%s' "$UI_BUF"
    UI_BODY_H=$body_h
  done
}

# Key handling for ui_select (shares its local variables). Returns 0 to keep going,
# 1 for back/quit, 10 when an item was chosen.
_ui_handle_key() {
  if (( filtering )); then
    case "$KEY" in
      ENTER|ESC) filtering=0; [[ "$KEY" == ESC ]] && { filter=""; _ui_rebuild_view; } ;;
      BACKSPACE) filter="${filter%?}"; _ui_rebuild_view; sel=0; top=0 ;;
      UP|DOWN|LEFT|RIGHT|PGUP|PGDN|HOME|END|TAB|OTHER) ;;
      *) filter+="$KEY"; _ui_rebuild_view; sel=0; top=0 ;;
    esac
    return 0
  fi
  case "$KEY" in
    UP|k) _ui_move -1 ;;
    DOWN|j) _ui_move 1 ;;
    PGUP) _ui_move $(( -UI_BODY_H )) ;;
    PGDN) _ui_move "$UI_BODY_H" ;;
    HOME|g) sel=0; _ui_move 0 ;;
    END|G) sel=$(( ${#view[@]} - 1 )); _ui_move 0 ;;
    ENTER|RIGHT|l)
      (( ${#view[@]} )) || return 0
      UI_SEL="${view[$sel]}"; return 10 ;;
    ESC|LEFT|h|BACKSPACE)
      if [[ -n "$filter" ]]; then filter=""; _ui_rebuild_view; else return 1; fi ;;
    q|Q) UI_QUIT=1; return 1 ;;
    /) filtering=1 ;;
  esac
  return 0
}

# Move the selection by <delta>, skipping spacer rows.
_ui_move() {
  local delta="$1" step=1 count=${#view[@]}
  (( count )) || return
  (( delta < 0 )) && step=-1
  sel=$(( sel + delta ))
  (( sel < 0 )) && sel=0
  (( sel > count - 1 )) && sel=$(( count - 1 ))
  while [[ -z "${UI_LABELS[${view[$sel]}]}" ]]; do
    sel=$(( sel + step ))
    if (( sel < 0 || sel > count - 1 )); then step=$(( -step )); sel=$(( sel + step )); fi
  done
}

# --------------------------------------------------------------- dialogs

_ui_box() {
  local -a lines=("$@")
  local w=0 l h x y r
  for l in "${lines[@]}"; do (( ${#l} > w )) && w=${#l}; done
  w=$(( w + 6 )); (( w < 40 )) && w=40; (( w > UI_COLS - 4 )) && w=$(( UI_COLS - 4 ))
  h=$(( ${#lines[@]} + 4 ))
  x=$(( (UI_COLS - w) / 2 + 1 )); y=$(( (UI_LINES - h) / 2 ))
  UI_BOX_X=$x; UI_BOX_Y=$y; UI_BOX_W=$w; UI_BOX_H=$h
  for (( r = 0; r < h; r++ )); do
    UI_BUF+="$E[$(( y + r ));${x}H$U_BOX$(printf '%*s' "$w" '')"
  done
  for r in "${!lines[@]}"; do
    UI_BUF+="$E[$(( y + 1 + r ));$(( x + 3 ))H$U_BOX$(ui_fit "${lines[$r]}" $(( w - 6 )))"
  done
  UI_BUF+="$U_RESET"
}

# ui_confirm <line> [line...]  -> 0 for Yes
ui_confirm() {
  local yes=0
  while true; do
    ui_size
    UI_BUF=""
    _ui_box "$@"
    local by=$(( UI_BOX_Y + UI_BOX_H - 2 )) bx=$(( UI_BOX_X + UI_BOX_W / 2 - 10 ))
    local ystyle="$U_BTN" nstyle="$U_BTN_ON"
    (( yes )) && { ystyle="$U_BTN_ON"; nstyle="$U_BTN"; }
    UI_BUF+="$E[$by;${bx}H$ystyle   Yes   $U_RESET$U_BOX  $nstyle   No    $U_RESET"
    printf '%s' "$UI_BUF"
    ui_key
    case "$KEY" in
      LEFT|RIGHT|TAB|h|l) yes=$(( 1 - yes )) ;;
      y|Y) return 0 ;;
      n|N|ESC|q) return 1 ;;
      ENTER) (( yes )) && return 0 || return 1 ;;
    esac
  done
}

# ui_alert <line> [line...]: message box, any key closes it.
ui_alert() {
  ui_size
  UI_BUF=""
  _ui_box "$@" ""
  UI_BUF+="$E[$(( UI_BOX_Y + UI_BOX_H - 2 ));$(( UI_BOX_X + UI_BOX_W / 2 - 4 ))H$U_BTN_ON   OK   $U_RESET"
  printf '%s' "$UI_BUF"
  ui_key
}

# ui_prompt <label> [default] -> sets UI_INPUT, returns 1 on Esc
ui_prompt() {
  local label="$1" value="${2:-}"
  while true; do
    ui_size
    UI_BUF=""
    _ui_box "$label" "" ""
    UI_BUF+="$E[$(( UI_BOX_Y + 3 ));$(( UI_BOX_X + 3 ))H$U_BTN_ON$(ui_fit "$value" $(( UI_BOX_W - 7 )))$U_RESET"
    UI_BUF+="$E[$(( UI_BOX_Y + UI_BOX_H - 2 ));$(( UI_BOX_X + 3 ))H$U_BOX${U_DIM}Enter to confirm $SYM_DOT Esc to cancel$U_RESET"
    printf '%s' "$UI_BUF"
    ui_key
    case "$KEY" in
      ENTER) UI_INPUT="$value"; return 0 ;;
      ESC) return 1 ;;
      BACKSPACE) value="${value%?}" ;;
      TIMEOUT|UP|DOWN|LEFT|RIGHT|PGUP|PGDN|HOME|END|TAB|OTHER) ;;
      *) value+="$KEY" ;;
    esac
  done
}

# Run a command and page its output.
ui_view() {
  local title="$1"; shift
  ui_leave
  if command -v less >/dev/null 2>&1; then
    # less gives ? : . % \ special meaning in prompts.
    local safe="$title"
    safe="${safe//\\/\\\\}"; safe="${safe//\?/\\?}"; safe="${safe//:/\\:}"; safe="${safe//./\\.}"; safe="${safe//%/\\%}"
    { printf '%s\n\n' "${C_BOLD}${C_CYAN}$title${C_RESET}"; "$@"; } 2>&1 |
      less -R -K -P " $safe  ·  ↑↓/PgUp/PgDn scroll  ·  q back to the menu "
  else
    clear; "$@"; echo; read -rsn1 -p "Press any key to go back..." _
  fi
  ui_enter
}

# Run a command in the plain terminal (live output), then wait for a key.
ui_pause() {
  local title="$1"; shift
  ui_leave
  clear
  printf '%s\n\n' "${C_BOLD}${C_CYAN}$title${C_RESET}"
  ( "$@" )
  local rc=$?
  echo
  read -rsn1 -p "${C_DIM}Press any key to go back to the menu...${C_RESET}" _
  ui_enter
  return $rc
}
