#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

DIR="$HOME/charts/$CHART"

# Start clean on a re-run: no release, no namespace, a fresh chart.
if helm -n "$NS" status "$RELEASE" >/dev/null 2>&1; then
  helm -n "$NS" uninstall "$RELEASE" --wait >/dev/null 2>&1 || true
fi
kubectl delete namespace "$NS" --ignore-not-found --wait=true --timeout=120s >/dev/null 2>&1 || true

mkdir -p "$HOME/charts"
rm -rf "${HOME:?}/charts/${CHART:?}"
helm create "$DIR" >/dev/null

# Pin the image: nginx:$OLD_TAG instead of the chart's appVersion.
sed -i -E "s/^appVersion:.*/appVersion: \"$OLD_TAG\"/" "$DIR/Chart.yaml"
sed -i -E "s/^  tag: \"\"/  tag: \"$OLD_TAG\"/" "$DIR/values.yaml"
grep -qE "^  tag: \"$OLD_TAG\"" "$DIR/values.yaml" || { echo "could not pin image.tag in values.yaml"; exit 1; }
helm template probe "$DIR" | grep -q "image: \"nginx:$OLD_TAG\"" ||
  { echo "chart does not render nginx:$OLD_TAG"; exit 1; }

sha256sum "$DIR/values.yaml" "$DIR/Chart.yaml" > "$KA_STATE/chart.sha256"
echo "chart created in $DIR"
