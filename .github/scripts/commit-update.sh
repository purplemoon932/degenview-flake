#!/usr/bin/env bash
set -euo pipefail

git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
if git ls-remote --exit-code origin "refs/heads/$BRANCH" >/dev/null; then
  git fetch origin "refs/heads/$BRANCH"
  git show FETCH_HEAD:version.json | cmp - version.json
else
  status=$?
  if [[ "$status" != 2 ]]; then
    exit "$status"
  fi
  git switch -c "$BRANCH"
  git add version.json
  git commit -m "degenview: $CURRENT -> $LATEST"
  git push origin "$BRANCH"
fi
