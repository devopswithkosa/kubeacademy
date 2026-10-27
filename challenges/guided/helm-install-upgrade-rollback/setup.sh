#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=helm-lab
DIR="$HOME/helm-lab"
ensure_ns "$NS"
mkdir -p "$DIR"
rm -rf "$DIR/web"
helm create "$DIR/web" >/dev/null
# Pin the image instead of the chart's appVersion default.
sed -i -E 's/^(  tag:)[[:space:]]*""/\1 "1.27-alpine"/' "$DIR/web/values.yaml"
grep -q 'tag: "1.27-alpine"' "$DIR/web/values.yaml"
