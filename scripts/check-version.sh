#!/bin/sh
# The machine check of one listed app's version.
# usage: scripts/check-version.sh <app id> <release tag> [<tag reviewed before>]   → check.json
# With the tag reviewed before (an update), it also lists the files changed since it.
# Needs: leafen (the newest release), git, the Go toolchain the worker's go.mod names.
set -eu
ID="$1"; TAG="$2"; BEFORE="${3:-}"
LINE=$(node -e 'const l=require("./apps.json").find(a=>a.id===process.argv[1]); if(!l){process.exit(1)} console.log(JSON.stringify(l))' "$ID")
REPO=$(printf '%s' "$LINE" | node -e 'console.log(JSON.parse(require("fs").readFileSync(0)).repo)')
KIND=$(printf '%s' "$LINE" | node -e 'console.log(JSON.parse(require("fs").readFileSync(0)).kind||"page-plugin")')
# The list takes no page plugins but Leafen's own (CONTRIBUTING.md).
if [ "$KIND" = page-plugin ] && [ "$REPO" != leafen-org/leafen ]; then
  echo "the list takes no page plugins: share $ID as its .leafenapp file or a release of $REPO, which administrators install from a file or by the repository's address" >&2
  exit 1
fi
WORK=$(mktemp -d)
# 1. The release's package, and the source at its tag. The package is the one
# whose manifest names this id (Leafen's own release carries all its page
# plugins), and its source the folder that holds that manifest: the
# repository, or for Leafen's own one of its catalog-apps/ folders.
gh release download "$TAG" --repo "$REPO" --dir "$WORK/release" --pattern '*.zip' --pattern '*.leafenapp'
gh release download "$TAG" --repo "$REPO" --dir "$WORK/shots" --pattern 'mobile-[0-9]*' --pattern 'desktop-[0-9]*' || mkdir -p "$WORK/shots"
git clone --quiet --depth 1 --branch "$TAG" "https://github.com/$REPO" "$WORK/source"
manifest_id() { unzip -p "$1" leafen-app.json leafen-service-app.json 2>/dev/null | node -e 'try { console.log(JSON.parse(require("fs").readFileSync(0)).id) } catch {}'; }
PACKAGE=""
for f in "$WORK"/release/*.zip "$WORK"/release/*.leafenapp; do
  if [ -e "$f" ] && [ "$(manifest_id "$f")" = "$ID" ]; then PACKAGE="$f"; break; fi
done
if [ -z "$PACKAGE" ]; then echo "the release $TAG of $REPO has no package of $ID" >&2; exit 1; fi
SOURCE="$WORK/source"
if [ "$REPO" = leafen-org/leafen ]; then
  for d in "$WORK"/source/catalog-apps/*/; do
    if node -e 'process.exit(require(process.argv[1] + "leafen-app.json").id === process.argv[2] ? 0 : 1)' "$d" "$ID" 2>/dev/null; then SOURCE="${d%/}"; break; fi
  done
fi
# An update: the files changed since the tag reviewed before.
CHANGED=""
if [ -n "$BEFORE" ] && [ "$BEFORE" != "$TAG" ]; then
  git -C "$WORK/source" fetch --quiet --depth 1 origin tag "$BEFORE"
  REL="."; [ "$SOURCE" = "$WORK/source" ] || REL="${SOURCE#"$WORK/source/"}"
  CHANGED=$(git -C "$WORK/source" diff --name-status "$BEFORE" "$TAG" -- "$REL" | head -300)
fi
# 2. Built again from the source: the same files as the release's package, its signature aside.
mkdir -p "$WORK/rebuilt" && (cd "$WORK/rebuilt" && leafen app build "$SOURCE" >&2)
REBUILT=$(ls "$WORK"/rebuilt/*.zip "$WORK"/rebuilt/*.leafenapp 2>/dev/null | head -1)
unzip -q "$PACKAGE" -d "$WORK/released" && unzip -q "$REBUILT" -d "$WORK/built"
rm -f "$WORK/released/signature.json" "$WORK/built/signature.json"
SAME=false; diff -r -q "$WORK/released" "$WORK/built" > "$WORK/differs.txt" && SAME=true
# 3. Obfuscated or minified source: lines over 2,000 characters, data written into the code as text, code built
# from strings.
READABLE=$(node scripts/readable-code.mjs "$SOURCE")
REMOTE=$(grep -rnE 'eval\(|new Function\(|importScripts\(|import\(["'"'"']https?:' "$SOURCE" --include='*.js' --include='*.ts' --include='*.html' | head -20 || true)
# 4. What it asks for, and where the code calls each (services' API paths, outside addresses).
CALLS=$(grep -rnoE '/api/leafen/v1/[a-z-]+|https?://[A-Za-z0-9.-]+' "$SOURCE" --include='*.go' --include='*.js' --include='*.ts' | sort -u | head -200)
# 5. What the list requires.
# The list takes open-source apps (CONTRIBUTING.md): the license the package names, and whether it is one.
LICENSE=$(node scripts/open-source.mjs "$(unzip -p "$PACKAGE" leafen-app.json leafen-service-app.json 2>/dev/null | node -e 'console.log(JSON.parse(require("fs").readFileSync(0)).license ?? "")')")
LISTED=$(leafen app publish "$PACKAGE" -o "$WORK/catalog" --screenshots "$WORK/shots" --listed \
  --package-url "https://leafen.org/apps/packages/$ID/$(basename "$PACKAGE")" 2>&1 || true)
node -e '
const [tag, same, readable, remote, calls, license, listed, before, changed] = process.argv.slice(1)
const lines = (text) => text.split("\n").filter(Boolean)
const out = { tag, sameAsSource: same === "true", ...JSON.parse(readable), remoteCode: lines(remote), calls: lines(calls), license: JSON.parse(license), listed }
if (before) Object.assign(out, { reviewedBefore: before, changedSince: lines(changed) })
console.log(JSON.stringify(out, null, 2))
' "$TAG" "$SAME" "$READABLE" "$REMOTE" "$CALLS" "$LICENSE" "$LISTED" "$BEFORE" "$CHANGED" > check.json
cat check.json
