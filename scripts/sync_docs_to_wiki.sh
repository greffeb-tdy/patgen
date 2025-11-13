#!/usr/bin/env bash
# Sync selected documentation files from main repo to GitLab wiki
# This syncs team/process docs; technical docs remain in MkDocs

set -euo pipefail

GROUP_PROJECT="elsys-design/patgen_stm32/patgen_stm32"
WIKI_REMOTE="https://oauth2:${GITLAB_TOKEN}@versioning.advans-group.com/${GROUP_PROJECT}.wiki.git"
TMP_DIR=$(mktemp -d)

echo ">>> Syncing docs/ to Wiki..."
git clone "$WIKI_REMOTE" "$TMP_DIR"

# Sync team/process documentation to wiki
echo "Copying ONBOARDING.md → Onboarding.md"
cp docs/ONBOARDING.md "$TMP_DIR/Onboarding.md"

echo "Copying HANDOVER_TEMPLATE.md → Handover-Template.md"
cp docs/HANDOVER_TEMPLATE.md "$TMP_DIR/Handover-Template.md"

echo "Copying CONTRIBUTORS.md → Team-Roster.md"
cp docs/CONTRIBUTORS.md "$TMP_DIR/Team-Roster.md"

cd "$TMP_DIR"
git config user.name "GitLab CI"
git config user.email "ci@gitlab.com"
git add .

if [ -n "$(git status --porcelain)" ]; then
  echo "Changes detected, committing and pushing..."
  git commit -m "docs: Sync from main repo ($(date -Iseconds))"
  git push
  echo "✓ Wiki updated successfully"
else
  echo "No changes to push"
fi

echo "✓ Sync complete"
