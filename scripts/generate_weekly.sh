#!/usr/bin/env bash
set -euo pipefail

GROUP_PROJECT="elsys-design/patgen_stm32/patgen_stm32"
API="https://versioning.advans-group.com/api/v4/projects/$(echo $GROUP_PROJECT | sed 's/\//%2F/g')"
OUTDIR="reports/weekly"
mkdir -p "$OUTDIR"
DATE=$(date +%Y-%m-%d)
OUT="$OUTDIR/$DATE-weekly.md"

echo "# Weekly Report – $DATE" > "$OUT"
echo "## Closed issues since last week" >> "$OUT"

curl -s --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "$API/issues?state=closed&updated_after=$(date -d 'last monday' +%Y-%m-%d)" \
  | jq -r '.[] | "- " + .title + " (" + .web_url + ")"' >> "$OUT"

git config user.name "CI Bot"
git config user.email "ci-bot@advans-group.com"
git add "$OUT"
git commit -m "Weekly report $DATE"
git push || echo "No push (probably no changes)"
