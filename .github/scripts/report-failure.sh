#!/usr/bin/env bash
set -euo pipefail

title="DegenView update failed: ${LATEST:-unknown version}"
existing=$(gh issue list --state open --search "in:title \"$title\"" \
  --json number,title --jq 'map(select(.title == "'"$title"'")) | .[0].number // empty')
if [[ -n "$existing" ]]; then
  gh issue comment "$existing" --body "Workflow run: $RUN_URL"
else
  gh issue create --title "$title" --body "Workflow run: $RUN_URL"
fi
