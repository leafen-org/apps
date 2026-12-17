#!/bin/sh
# Keeps a reviewed version's copies in this repository's releases and writes its
# entry with the fixed leafen.org addresses (draft — not run on GitHub yet).
# usage: scripts/copy-version.sh <app id> <the app's release tag>   → catalog/apps/<id>/app.json
# Needs: gh signed in with this repository's write access, leafen (the newest release).
set -eu
ID="$1"; TAG="$2"
LINE=$(node -e 'const l=require("./apps.json").find(a=>a.id===process.argv[1]); if(!l){process.exit(1)} console.log([l.repo, l.kind||"page-plugin", l.category, l.example ? "example" : "-", l.minLeafen||"-"].join(" "))' "$ID")
REPO=$(echo "$LINE" | cut -d' ' -f1); KIND=$(echo "$LINE" | cut -d' ' -f2); CATEGORY=$(echo "$LINE" | cut -d' ' -f3)
EXAMPLE=$(echo "$LINE" | cut -d' ' -f4); MIN=$(echo "$LINE" | cut -d' ' -f5)
WORK=$(mktemp -d)
# A page plugin's package is a .leafenapp and an app's a .zip (a release of leafen-org/leafen
# also carries the desktop zips, which aren't to be fetched).
if [ "$KIND" = page-plugin ]; then PATTERN='*.leafenapp'; else PATTERN='*.zip'; fi
gh release download "$TAG" --repo "$REPO" --dir "$WORK/package" --pattern "$PATTERN"
gh release download "$TAG" --repo "$REPO" --dir "$WORK/shots" --pattern 'mobile-[0-9]*' --pattern 'desktop-[0-9]*' || mkdir -p "$WORK/shots"
# The package whose manifest is this id: a release of leafen-org/leafen carries
# all of Leafen's page plugins, and any release may carry other zips.
PACKAGE=""
for candidate in "$WORK"/package/*; do
  manifest=$(unzip -p "$candidate" leafen-app.json 2>/dev/null || unzip -p "$candidate" leafen-service-app.json 2>/dev/null || true)
  if [ -n "$manifest" ] && [ "$(printf '%s' "$manifest" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{console.log(JSON.parse(s).id)}catch{console.log("")}})')" = "$ID" ]; then
    [ -z "$PACKAGE" ] || { echo "the release $TAG of $REPO has two packages of $ID" >&2; exit 1; }
    PACKAGE=$candidate
  fi
done
[ -n "$PACKAGE" ] || { echo "the release $TAG of $REPO has no package of $ID" >&2; exit 1; }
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
# takes its category from its line (a page plugin's comes from its manifest). The entry names
# the source's repository, which the app's details link to; a line marked "example" is one of
# Leafen's sample apps, and "minLeafen" the oldest Leafen it installs on.
set -- --repo "$REPO"
[ "$KIND" != service-app ] || set -- "$@" --category "$CATEGORY"
[ "$EXAMPLE" != example ] || set -- "$@" --example
[ "$MIN" = - ] || set -- "$@" --min-leafen "$MIN"
# The list's review fields (--listed) are an app's on the platform; Leafen's own page plugins go without them.
[ "$KIND" != service-app ] || set -- "$@" --listed
leafen app publish "$PACKAGE" -o catalog "$@" --screenshots "$WORK/shots" \
  --package-url "https://leafen.org/apps/packages/$ID/$FILE" \
  --screenshots-url "https://leafen.org/apps/screenshots/$ID/$VERSION"
