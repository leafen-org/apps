#!/bin/sh
# The machine check of one listed app's version (draft — not run on GitHub yet).
# usage: scripts/check-version.sh <app id> <release tag>   → check.json
# Needs: leafen (the newest release), git, the Go toolchain the worker's go.mod names.
set -eu
ID="$1"; TAG="$2"
LINE=$(node -e 'const l=require("./apps.json").find(a=>a.id===process.argv[1]); if(!l){process.exit(1)} console.log(JSON.stringify(l))' "$ID")
REPO=$(printf '%s' "$LINE" | node -e 'console.log(JSON.parse(require("fs").readFileSync(0)).repo)')
KIND=$(printf '%s' "$LINE" | node -e 'console.log(JSON.parse(require("fs").readFileSync(0)).kind||"page-plugin")')
# The list takes no page plugins but Leafen's own (README.md).
if [ "$KIND" = page-plugin ] && [ "$REPO" != leafen-org/leafen ]; then
  echo "the list takes no page plugins: share $ID as its .leafenapp file or a release of $REPO, which administrators install from a file or by the repository's address" >&2
  exit 1
fi
WORK=$(mktemp -d)
# 1. The release's package, and the source at its tag.
gh release download "$TAG" --repo "$REPO" --dir "$WORK/release" --pattern '*.zip' --pattern '*.leafenapp'
gh release download "$TAG" --repo "$REPO" --dir "$WORK/shots" --pattern 'mobile-[0-9]*' --pattern 'desktop-[0-9]*' || mkdir -p "$WORK/shots"
git clone --quiet --depth 1 --branch "$TAG" "https://github.com/$REPO" "$WORK/source"
PACKAGE=$(ls "$WORK"/release/*.zip "$WORK"/release/*.leafenapp 2>/dev/null | head -1)
# 2. Built again from the source: the same files as the release's package, its signature aside.
mkdir -p "$WORK/rebuilt" && (cd "$WORK/rebuilt" && leafen app build "$WORK/source")
REBUILT=$(ls "$WORK"/rebuilt/*.zip "$WORK"/rebuilt/*.leafenapp 2>/dev/null | head -1)
unzip -q "$PACKAGE" -d "$WORK/released" && unzip -q "$REBUILT" -d "$WORK/built"
rm -f "$WORK/released/signature.json" "$WORK/built/signature.json"
SAME=false; diff -r -q "$WORK/released" "$WORK/built" > "$WORK/differs.txt" && SAME=true
# 3. Obfuscated or minified source: long lines, packed scripts, code built from strings.
MINIFIED=$(find "$WORK/source" -name node_modules -prune -o \( -name '*.js' -o -name '*.ts' -o -name '*.go' -o -name '*.html' \) -type f -print |
  xargs awk 'length($0) > 500 { print FILENAME ":" FNR; nextfile }' | head -20)
REMOTE=$(grep -rnE 'eval\(|new Function\(|importScripts\(|import\(["'"'"']https?:' "$WORK/source" --include='*.js' --include='*.ts' --include='*.html' | head -20 || true)
# 4. What it asks for, and where the code calls each (services' API paths, outside addresses).
CALLS=$(grep -rnoE '/api/leafen/v1/[a-z-]+|https?://[A-Za-z0-9.-]+' "$WORK/source" --include='*.go' --include='*.js' --include='*.ts' | sort -u | head -200)
# 5. What the list requires.
LISTED=$(leafen app publish "$PACKAGE" -o "$WORK/catalog" --screenshots "$WORK/shots" --listed \
  --package-url "https://leafen.org/apps/packages/$ID/$(basename "$PACKAGE")" 2>&1 || true)
node -e '
const [same, minified, remote, calls, listed] = process.argv.slice(1)
console.log(JSON.stringify({ sameAsSource: same === "true", minified: minified.split("\n").filter(Boolean),
  remoteCode: remote.split("\n").filter(Boolean), calls: calls.split("\n").filter(Boolean), listed }, null, 2))
' "$SAME" "$MINIFIED" "$REMOTE" "$CALLS" "$LISTED" > check.json
cat check.json
