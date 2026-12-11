#!/bin/sh
# Trim OpenList v4.2.10 source for a minimal router build.
# Called from the OpenWrt package Build/Prepare with the source dir as $1.
set -e
SRC="$1"

# Locate the real source root (github tarballs wrap files in OpenList-<ver>/).
if [ ! -f "$SRC/go.mod" ]; then
    SUB=$(find "$SRC" -maxdepth 2 -name go.mod -printf '%h\n' 2>/dev/null | head -n1)
    if [ -n "$SUB" ]; then
        SRC="$SUB"
    fi
fi
echo "trim source root: $SRC"
test -f "$SRC/go.mod" || { echo "ERROR: go.mod not found under $1"; exit 1; }

# 1) drivers/all.go: keep only the selected storage drivers.
KEEP='139 189 alias alist_v3 baidu_netdisk cloudreve cloudreve_v4 ftp ilanzou lanzou local onedrive onedrive_sharelink openlist openlist_share s3 sftp virtual webdav wopan'
ALLGO="$SRC/drivers/all.go"
{
  echo 'package drivers'
  echo
  echo 'import ('
  for d in $KEEP; do
    echo "	_ \"github.com/OpenListTeam/OpenList/v4/drivers/$d\""
  done
  echo ')'
  echo
  echo '// All do nothing, just for import'
  echo 'func All() {}'
} > "$ALLGO"

# 2) cmd/root.go: drop ONLY the offline-download registration.
#    KEEP internal/archive: it registers /api/public/archive_extensions.
#    Removing it makes that API return data:null, which crashes the frontend
#    (archiveExtensions.some() on null -> "Cannot read properties of null").
#    Use grep -v (busybox-friendly) instead of sed with unusual delimiters.
ROOTGO="$SRC/cmd/root.go"
grep -v 'internal/offline_download"' "$ROOTGO" > "$ROOTGO.tmp"
mv "$ROOTGO.tmp" "$ROOTGO"

# 3) Embed only the lite frontend bootstrap index.html (JS/CSS load from CDN at runtime).
mkdir -p "$SRC/public/dist"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL --max-time 30 \
    "https://cdn.jsdelivr.net/npm/@openlist-frontend/openlist-frontend@4.2.9/dist/index.html" \
    -o "$SRC/public/dist/index.html" || echo 'curl failed; index.html will use fallback'
fi
if [ ! -s "$SRC/public/dist/index.html" ]; then
  echo '<!doctype html><html><body>OpenList frontend CDN unavailable</body></html>' > "$SRC/public/dist/index.html"
fi

echo "openlist trimmed: $(echo $KEEP | wc -w) drivers kept, lite frontend bootstrap embedded"
