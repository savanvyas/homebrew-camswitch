#!/usr/bin/env bash
set -euo pipefail

cask="${CASK_PATH:-Casks/camswitch.rb}"
default_branch="${DEFAULT_BRANCH:-}"
dry_run="${DRY_RUN:-0}"

version_json="$(curl -fsSL "https://camswitch.app/version.json")"
version="$(jq -r '.version' <<<"$version_json")"
build="$(jq -r '.build' <<<"$version_json")"

if [[ -z "$version" || "$version" == "null" || -z "$build" || "$build" == "null" ]]; then
  echo "version.json is missing version or build; leaving the cask unchanged."
  exit 0
fi

current="$(sed -n 's/^[[:space:]]*version "\([^"]*\)".*/\1/p' "$cask" | head -n 1)"
latest="${version},${build}"

if [[ "$current" == "$latest" ]]; then
  echo "Cask is already at ${latest}; no change."
  exit 0
fi

dmg_url="$(jq -r --argjson build "$build" --arg version "$version" '
  (
    (.archive // [])
    | map(select(.build == $build and (.url | type == "string") and .url != ""))
    | .[0].url
  ) // "https://download.camswitch.app/CamSwitch-\($version)-\($build).dmg"
' <<<"$version_json")"

if [[ -z "$dmg_url" || "$dmg_url" == "null" ]]; then
  dmg_url="https://download.camswitch.app/CamSwitch-${version}-${build}.dmg"
fi

dmg_path="$(mktemp)"
http_code="$(curl -sS -L -o "$dmg_path" -w "%{http_code}" "$dmg_url" || true)"

if [[ "$http_code" != "200" ]]; then
  echo "DMG ${dmg_url} returned HTTP ${http_code}; leaving the cask unchanged."
  rm -f "$dmg_path"
  exit 0
fi

sha256="$(sha256sum "$dmg_path" | awk '{print $1}')"
rm -f "$dmg_path"

if [[ ! "$sha256" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Failed to compute a SHA-256 for ${dmg_url}."
  exit 1
fi

python3 - "$cask" "$latest" "$sha256" <<'PY'
import pathlib
import re
import sys

path = pathlib.Path(sys.argv[1])
version = sys.argv[2]
sha256 = sys.argv[3]
text = path.read_text()
updated, version_count = re.subn(
    r'(?m)^(\s*version\s+")[^"]+(")',
    rf'\g<1>{version}\2',
    text,
    count=1,
)
updated, sha_count = re.subn(
    r'(?m)^(\s*sha256\s+")[^"]+(")',
    rf'\g<1>{sha256}\2',
    updated,
    count=1,
)
if version_count != 1 or sha_count != 1:
    raise SystemExit("Could not update version and sha256 in the cask")
path.write_text(updated)
PY

if git diff --quiet -- "$cask"; then
  echo "Cask content did not change after processing ${latest}."
  exit 0
fi

if [[ "$dry_run" == "1" ]]; then
  echo "DRY_RUN: would update cask to ${latest} (${sha256})."
  git diff -- "$cask" || true
  exit 0
fi

if [[ -z "$default_branch" ]]; then
  echo "DEFAULT_BRANCH is required to commit the cask update."
  exit 1
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add "$cask"
git commit -m "Update CamSwitch to ${version} build ${build}"
git push origin "HEAD:${default_branch}"
echo "Updated cask to ${latest} (${sha256})."
