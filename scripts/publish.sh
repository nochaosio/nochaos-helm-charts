#!/usr/bin/env bash
# Pushes every chart version that GHCR does not have yet. Subcharts first:
# the umbrella chart packs them from file://. Needs GH_TOKEN and REGISTRY.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
printf '%s' "$GH_TOKEN" | helm registry login ghcr.io -u "${GITHUB_ACTOR:-x}" --password-stdin
out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
helm dependency build "$root/charts/nochaos" >/dev/null
for chart in nochaos-platform nochaos-stores nochaos-stream nochaos; do
  version="$(sed -n 's/^version: *//p' "$root/charts/$chart/Chart.yaml")"
  if helm show chart "$REGISTRY/$chart" --version "$version" >/dev/null 2>&1; then
    echo "have $chart $version"; continue
  fi
  helm package "$root/charts/$chart" -d "$out" >/dev/null
  helm push "$out/$chart-$version.tgz" "$REGISTRY"
  echo "pushed $chart $version"
done
