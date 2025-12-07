#!/usr/bin/env bash
set -euo pipefail

SUMMARY_PATH="$1"
GITHUB_TOKEN="${2:-}"

if [[ ! -f "$SUMMARY_PATH" ]]; then
  echo "summary.json not found at $SUMMARY_PATH"
  exit 1
fi

SUMMARY_TEXT=$(cat "$SUMMARY_PATH" | tr -d '\n' | sed 's/"/\\"/g')
BRANCH="cline/autofix-$(date +%s)"

# make sure we have a clean working tree
git fetch origin || true

# create new branch
git checkout -b "$BRANCH"

PATCH_APPLIED=false

# Demo heuristic: if app/index.js contains 'return a + b', replace it with numeric add
if grep -q "return a + b" app/index.js 2>/dev/null; then
  echo "Applying safe demo patch to app/index.js"
  sed -i.bak 's/return a + b;/return Number(a) + Number(b);/' app/index.js || true
  git add app/index.js
  git commit -m "Autofix: convert to numeric add (demo heuristic)" || true
  PATCH_APPLIED=true
fi

# If no patch applied, create DIAGNOSTIC.md with the summary for human review
if [[ "$PATCH_APPLIED" = false ]]; then
  echo "No automatic patch applied. Creating diagnostic file."
  echo "Diagnostic summary:" > DIAGNOSTIC.md
  echo "$SUMMARY_TEXT" >> DIAGNOSTIC.md
  git add DIAGNOSTIC.md
  git commit -m "Diagnostic: CI failure summary"
fi

# Push branch (requires origin remote)
git push -u origin "$BRANCH"

# Create a draft PR using gh (GitHub CLI)
PR_URL=$(gh pr create --title "Cline: Autofix / Diagnostic" --body "Autofix suggested by Cline. Summary:\\n\\n$SUMMARY_TEXT" --label "autofix" --draft || echo "PR creation failed")
echo "$PR_URL" > pr_url.txt
echo "PR info saved to pr_url.txt"
