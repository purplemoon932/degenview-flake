#!/usr/bin/env bash
set -euo pipefail

jq -e '
  select(.digest | strings | test("^sha256:[0-9a-f]{64}$"))
  | {version, sha256: (.digest | sub("^sha256:"; ""))}
' "$RUNNER_TEMP/candidate.json" > "$RUNNER_TEMP/version.json"
cp "$RUNNER_TEMP/version.json" version.json
