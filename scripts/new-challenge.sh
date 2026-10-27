#!/usr/bin/env bash
# Scaffold a challenge from templates/:  lab new <id> [--track community] [--guided]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

id="" track="community" kind="task"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --track) track="$2"; shift 2 ;;
    --guided) kind="guided"; shift ;;
    -*) echo "unknown option: $1" >&2; exit 1 ;;
    *) id="$1"; shift ;;
  esac
done
[[ -n "$id" ]] || { echo "usage: lab new <id> [--track community] [--guided]" >&2; exit 1; }
[[ "$id" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "id must be lowercase letters, digits and dashes" >&2; exit 1; }
if compgen -G "$ROOT/challenges/*/$id" >/dev/null; then
  echo "a challenge called '$id' already exists" >&2; exit 1
fi

dest="$ROOT/challenges/$track/$id"
mkdir -p "$(dirname "$dest")"
cp -R "$ROOT/templates/$kind" "$dest"
title="$(echo "$id" | tr '-' ' ')"
find "$dest" -type f -exec sed -i.bak -e "s/__ID__/$id/g" -e "s/__TITLE__/$title/g" {} \;
find "$dest" -name '*.bak' -delete
chmod +x "$dest"/*.sh "$dest"/steps/*.sh 2>/dev/null || true

echo "Created $dest"
echo "Next: edit the files, then run 'lab lint' and 'lab start $id' on a cluster."
