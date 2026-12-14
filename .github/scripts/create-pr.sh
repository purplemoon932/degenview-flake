#!/usr/bin/env bash
set -euo pipefail

: "${BRANCH:?BRANCH is required}"
: "${CURRENT:?CURRENT is required}"
: "${LATEST:?LATEST is required}"
: "${RELEASE:?RELEASE is required}"
: "${ARCHIVE_URL:?ARCHIVE_URL is required}"
: "${REPO:?REPO is required}"
: "${BASE_BRANCH:?BASE_BRANCH is required}"

sha256=$(jq -er .sha256 version.json)
body="$RUNNER_TEMP/pr-body.md"

gh label create automated-update \
  --color 0e8a16 \
  --description "Automated DegenView update" 2>/dev/null || true

cat > "$body" <<EOF
## DegenView \`$LATEST\`

- Previous version: \`$CURRENT\`
- Release date: $RELEASE
- Linux x64 archive: $ARCHIVE_URL
- SHA-256 (hex): \`$sha256\`

Automated checks passed:

- \`nix flake check\` (builds the package)

### Manual check

\`\`\`bash
nix run "github:$REPO?ref=$BRANCH"
\`\`\`
EOF

gh pr create --draft \
  --base "$BASE_BRANCH" \
  --head "$BRANCH" \
  --title "degenview: $CURRENT -> $LATEST" \
  --body-file "$body" \
  --label automated-update
