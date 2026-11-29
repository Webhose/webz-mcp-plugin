#!/usr/bin/env bash
# Replaces skills/ and plugins/*/skills/ with the skills of one https://github.com/Webhose/skills release.
# They are generated: change a skill in that repository, never here.
#   scripts/sync-skills.sh          rebuild skills/ from the tag pinned in SKILLS_VERSION
#   scripts/sync-skills.sh v1.2.0   pin another release
set -euo pipefail
cd "$(dirname "$0")/.."

tag="${1:-$(cat SKILLS_VERSION)}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Usage: $0 [vX.Y.Z]" >&2; exit 2; }

# Skills whose tool this plugin's server, https://mcp.webz.io/mcp, does not serve.
exclude="webz-news-search"
# The product plugin under plugins/ that carries each skill, the one whose server serves its tool.
products="webz-news:news webz-blogs:blogs webz-forums:forums webz-seg-news:news-segmentation
  webz-seg-blogs:blogs-segmentation webz-seg-forums:forums-segmentation webz-news-answers:news-answers
  webz-news-search:news-search"

fresh="$(mktemp -d)"
trap 'rm -rf "$fresh"' EXIT
curl -fsSL "https://github.com/Webhose/skills/archive/refs/tags/$tag.tar.gz" \
  | tar -xz -C "$fresh" --strip-components=2 --wildcards '*/skills/*'
[ -n "$(ls "$fresh")" ] || { echo "No skills in $tag" >&2; exit 1; }

for pair in $products; do
  skill="${pair%%:*}" plugin="plugins/webz-io-${pair#*:}"
  rm -rf "$plugin/skills"
  [ -d "$fresh/$skill" ] || { echo "$tag has no $skill" >&2; continue; }
  mkdir -p "$plugin/skills"
  cp -r "$fresh/$skill" "$plugin/skills/"
done
for name in $exclude; do rm -rf "${fresh:?}/$name"; done

rm -rf skills
mkdir skills
cp -r "$fresh"/. skills/
echo "$tag" > SKILLS_VERSION
echo "skills/ is now $tag: $(ls skills | tr '\n' ' ')"
echo "plugins/*/skills/ are now $tag: $(ls -d plugins/*/skills/* 2>/dev/null | sed 's|plugins/||; s|/skills/| -> |' | tr '\n' ' ')"
