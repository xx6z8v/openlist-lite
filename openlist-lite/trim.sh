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

# 2) cmd/root.go: drop offline-download + archive registrations.
#    Use grep -v (busybox-friendly) instead of sed with unusual delimiters.
ROOTGO="$SRC/cmd/root.go"
grep -v 'internal/archive"' "$ROOTGO" | grep -v 'internal/offline_download"' > "$ROOTGO.tmp"
mv "$ROOTGO.tmp" "$ROOTGO"

# 3) No embedded frontend: keep public/dist with a placeholder so go:embed works.
mkdir -p "$SRC/public/dist"
echo 'placeholder - frontend served from CDN (lite)' > "$SRC/public/dist/.keep"

echo "openlist trimmed: $(echo $KEEP | wc -w) drivers kept, frontend removed"
