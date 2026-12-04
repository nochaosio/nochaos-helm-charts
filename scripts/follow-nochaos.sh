#!/usr/bin/env bash
# Opens a pull request moving the charts to the latest nochaos release, if
# they are not on it yet and no such pull request is open. Needs GH_TOKEN.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
tag=$(gh api repos/nochaosio/nochaos/releases/latest --jq .tag_name)
app=${tag#v}
current=$(sed -n 's/^appVersion: *"\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' charts/nochaos/Chart.yaml)
[ "$app" != "$current" ] || { echo "charts already on nochaos $app"; exit 0; }
branch="follow/nochaos-$app"
if gh pr list --head "$branch" --state open --json number --jq 'length' | grep -qv '^0$'; then
  echo "pull request for $app already open"; exit 0
fi
git switch -c "$branch"
bump() { awk -F. -v OFS=. '{ $3 = $3 + 1; print }' <<<"$1"; }
for c in nochaos-platform nochaos-stores nochaos-stream nochaos; do
  f="charts/$c/Chart.yaml"
  v=$(sed -n 's/^version: *//p' "$f"); nv=$(bump "$v")
  sed -i "s/^version: .*/version: $nv/; s/^appVersion: .*/appVersion: \"$app\"/" "$f"
  # The umbrella pins its subcharts by version.
  [ "$c" = nochaos ] || sed -i "/name: $c\$/,/version:/ s/version: .*/version: $nv/" charts/nochaos/Chart.yaml
done
helm dependency update charts/nochaos >/dev/null
rm -rf charts/nochaos/charts
scripts/check.sh
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -qam "feat: nochaos $app"
git push -q origin "$branch"
gh pr create --title "feat: nochaos $app" --body "Moves every chart to nochaos $app ([release notes](https://github.com/nochaosio/nochaos/releases/tag/$tag)) and bumps their patch versions."
