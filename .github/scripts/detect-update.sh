#!/usr/bin/env bash
set -euo pipefail

current=$(jq -er .version version.json)
echo "current=$current" >> "$GITHUB_OUTPUT"
gh api 'repos/degenview/degenview/releases?per_page=100' > "$RUNNER_TEMP/releases.json"
jq --arg current "$current" '
  def version_key:
    capture("^(?<major>[0-9]+)\\.(?<minor>[0-9]+)\\.(?<patch>[0-9]+)(-rc\\.(?<rc>[0-9]+))?$")
    | [(.major|tonumber), (.minor|tonumber), (.patch|tonumber),
       (if .rc == null then [1, 0] else [0, (.rc|tonumber)] end)];
  ($current | version_key) as $installed
  | [ .[] | select(.draft | not) | .tag_name as $tag
      | .published_at as $published_at
      | ($tag | ltrimstr("v") | version_key) as $key
      | select($key > $installed)
      | .assets[] | select(.name == "DegenView-\($tag)-linux-x64.tar.gz")
      | {version: ($tag | ltrimstr("v")), key: $key, digest,
         published_at: $published_at, url: .browser_download_url} ]
  | max_by(.key)
' "$RUNNER_TEMP/releases.json" > "$RUNNER_TEMP/candidate.json"
latest=$(jq -r '.version // empty' "$RUNNER_TEMP/candidate.json")
if [[ -z "$latest" ]]; then
  exit 0
fi
branch="update/degenview-$latest"
echo "latest=$latest" >> "$GITHUB_OUTPUT"
echo "branch=$branch" >> "$GITHUB_OUTPUT"
jq -er '"release=\(.published_at | split("T")[0])", "archive_url=\(.url | strings)"' \
  "$RUNNER_TEMP/candidate.json" >> "$GITHUB_OUTPUT"
existing=$(gh pr list --state all --head "$branch" --json number --jq '.[0].number // empty')
if [[ -z "$existing" ]]; then
  echo 'update=true' >> "$GITHUB_OUTPUT"
fi
