#!/bin/sh
# Keeps a reviewed version's copies in this repository's releases and writes its
# entry with the fixed leafen.org addresses (draft — not run on GitHub yet).
# usage: scripts/copy-version.sh <app id> <the app's release tag>   → catalog/apps/<id>/app.json
# Needs: gh signed in with this repository's write access, leafen (the newest release).
set -eu
ID="$1"; TAG="$2"
LINE=$(node -e 'const l=require("./apps.json").find(a=>a.id===process.argv[1]); if(!l){process.exit(1)} console.log([l.repo, l.kind||"page-plugin", l.category].join(" "))' "$ID")
REPO=${LINE%% *}; KIND=$(echo "$LINE" | cut -d' ' -f2); CATEGORY=${LINE##* }
WORK=$(mktemp -d)
gh release download "$TAG" --repo "$REPO" --dir "$WORK/package" --pattern '*.zip' --pattern '*.leafenapp'
gh release download "$TAG" --repo "$REPO" --dir "$WORK/shots" --pattern 'mobile-[0-9]*' --pattern 'desktop-[0-9]*' || mkdir -p "$WORK/shots"
PACKAGE=$(ls "$WORK"/package/* | head -1)
FILE=$(basename "$PACKAGE")
VERSION=$(node -e 'const m=/^.*?-(\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)\.(zip|leafenapp)$/.exec(process.argv[1]); if(!m){process.exit(1)} console.log(m[1])' "$FILE")
# The app's release in this repository, made once; it never becomes the latest release.
gh release view "$ID" --repo leafen-org/apps >/dev/null 2>&1 ||
  gh release create "$ID" --repo leafen-org/apps --latest=false --title "$ID" --notes "Copies of the listed versions of $ID."
# The version's files added, none replaced (no --clobber: a name already there stops it).
mkdir -p "$WORK/upload"
cp "$PACKAGE" "$WORK/upload/$FILE"
for shot in "$WORK"/shots/*; do [ -e "$shot" ] && cp "$shot" "$WORK/upload/$VERSION-$(basename "$shot")"; done
gh release upload "$ID" --repo leafen-org/apps "$WORK"/upload/*
# The entry, by the addresses leafen.org sends on to those copies; an app on the app platform
# takes its category from its line (a page plugin's comes from its manifest).
set --
[ "$KIND" != service-app ] || set -- --category "$CATEGORY"
leafen app publish "$PACKAGE" -o catalog "$@" --screenshots "$WORK/shots" --listed \
  --package-url "https://leafen.org/apps/packages/$ID/$FILE" \
  --screenshots-url "https://leafen.org/apps/screenshots/$ID/$VERSION"
