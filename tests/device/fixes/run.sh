#!/bin/sh
# Tests HisnFix on an iPhone with ordinary data, without installing anything and without touching system programs.
# usage: HISN_SSH="ssh -p 2222 root@127.0.0.1" sh tests/device/fixes/run.sh
set -e
[ -n "$HISN_SSH" ] || { echo "Set HISN_SSH to the command that reaches your iPhone as root, see the first lines of this file."; exit 2; }
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../../.." && pwd); w=$(mktemp -d); phone=/var/jb/tmp/hisn-fixes
trap 'rm -rf "$w"; $HISN_SSH "rm -rf $phone" 2>/dev/null' EXIT

# a copy of HisnFix that reads its own policy: everything on
mkdir -p "$w/src" "$w/out"
cp -R "$root/shared" "$root/fixes" "$w/src/"; rm -rf "$w/src/fixes/.theos"
export THEOS="${THEOS:-$HOME/theos}"
make -C "$w/src/fixes" FINALPACKAGE=1 HISN_TEST_POLICY=$phone/policy.conf >"$w/log" 2>&1 || { cat "$w/log"; exit 1; }
cp "$w/src/fixes/.theos/obj/HisnFix.dylib" "$w/out/"
{ printf 'version=1\nenabled=1\nlevel=3\n'; sed -n 's/^ *X([A-Z]*, *"[^"]*", *"\([^"]*\)".*/\1=1/p' "$root/shared/hisn_fixes.h"; } >"$w/out/policy.conf"

for a in arm64 arm64e; do for p in same install cost; do
    xcrun -sdk iphoneos clang -arch $a -miphoneos-version-min=15.0 -fobjc-arc -O1 -framework UIKit -framework CoreText -framework CoreGraphics -framework Foundation "$here/$p.m" -o "$w/out/$p.$a"
    ldid -S "$w/out/$p.$a"
done; done
clang "$here/pack.c" -lcompression -o "$w/pack"
head -c 500000 "$root/db/hisn-db.json" >"$w/out/page.txt"
"$w/pack" <"$w/out/page.txt" >"$w/out/page.br"; gzip -c "$w/out/page.txt" >"$w/out/page.gz"

cat >"$w/out/go.sh" <<'EOF'
export PATH=/var/jb/usr/bin:/var/jb/bin:/usr/bin:/bin
cd "$1"; chown -R root .; chmod 755 .; chmod 644 policy.conf; bad=0; F=/System/Library/PrivateFrameworks
for a in arm64 arm64e; do
    mkdir -p T$a.app S$a; cp same.$a T$a.app/same; cp cost.$a T$a.app/cost; cp cost.$a S$a/cost
    for n in imagent profiled ASVAssetViewer ASVAssetThumbnail; do cp install.$a S$a/$n; done
    T$a.app/same . >a 2>a.err; T$a.app/same . ./HisnFix.dylib >b 2>b.err; tail -qn 1 a.err b.err
    if [ -s a ] && [ $(grep -c bytes a) = 3 ] && [ $(grep -c "^one call" a) = 6 ] && cmp -s a b; then echo "ok   $a: 3 downloads, 6 one-call answers and 16 texts are identical"; else echo "FAIL $a: results differ"; diff a b; bad=1; fi
    grep -q "^one call replaced" b.err || { echo "FAIL $a: the one-call decoder of an app is still Apple's"; bad=1; }
    S$a/imagent ./HisnFix.dylib /System/Library/Messages/PlugIns/iMessage.imservice/iMessage 2>/dev/null >r
    S$a/profiled ./HisnFix.dylib $F/ManagedConfiguration.framework/ManagedConfiguration 2>/dev/null >>r
    S$a/ASVAssetViewer ./HisnFix.dylib $F/AssetViewer.framework/AssetViewer 2>/dev/null >>r
    S$a/ASVAssetThumbnail ./HisnFix.dylib $F/AssetViewer.framework/AssetViewer 2>/dev/null >>r
    cat r
    if [ $(grep -c HISNFIX1 r) = 4 ] && ! grep -q "=-1," r && [ $(grep -c "refused$" r) = 2 ] && grep -q "camera setting allowed" r; then echo "ok   $a: every patch found its place"; else echo "FAIL $a: see the lines above (=-1 means a fix could not be installed)"; bad=1; fi
    echo "     $a app:     $(T$a.app/cost ./HisnFix.dylib 2>/dev/null)"; echo "     $a service: $(S$a/cost ./HisnFix.dylib 2>/dev/null)"
done
exit $bad
EOF
COPYFILE_DISABLE=1 tar -C "$w/out" --no-xattrs -cf - . | $HISN_SSH "/var/jb/usr/bin/mkdir -p $phone && /var/jb/usr/bin/tar -C $phone -xf - && /var/jb/usr/bin/sh $phone/go.sh $phone"
