#!/bin/sh
# Tests backup.files and backup.restore with Apple's own backup code, on ordinary databases that the test makes itself.
# It copies Apple's backup program from your iPhone, calls its classes in a process of its own and removes everything
# again. No backup is made, nothing is installed and no data of the iPhone is read.
# usage: HISN_SSH="ssh -p 2222 root@127.0.0.1" sh tests/device/backup/run.sh
set -e
[ -n "$HISN_SSH" ] || { echo "Set HISN_SSH to the command that reaches your iPhone as root, see the first lines of this file."; exit 2; }
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../../.." && pwd); w=$(mktemp -d); phone=/var/jb/tmp/hisn-backup
trap 'rm -rf "$w"; $HISN_SSH "rm -rf $phone" 2>/dev/null' EXIT
T=${THEOS:-$HOME/theos}/vendor; mkdir "$w/out"
$HISN_SSH "cat /usr/libexec/BackupAgent2" >"$w/agent"
lipo -thin arm64e "$w/agent" -output "$w/thin" 2>/dev/null || cp "$w/agent" "$w/thin"
python3 -I "$here/as_library.py" "$w/thin" "$w/out/agent.dylib"; ldid -S "$w/out/agent.dylib"
arch=$(lipo -archs "$w/out/agent.dylib")
xcrun -sdk iphoneos clang -arch "$arch" -miphoneos-version-min=15.0 -fobjc-arc -Wall -Wextra -framework Foundation -lsqlite3 -I"$T/include" -F"$T/lib" -L"$T/lib" \
    "$here/backup.m" "$root/fixes/fix_backup.c" "$root/fixes/fix_restore.c" -Wl,-undefined,dynamic_lookup -o "$w/out/backup" 2>"$w/log" || { cat "$w/log"; exit 1; }
ldid -S "$w/out/backup"
# The databases lie outside of /var/jb/tmp, because iOS gives files there no protection class and Apple's code needs one.
COPYFILE_DISABLE=1 tar -C "$w/out" --no-xattrs -cf - . | $HISN_SSH "/var/jb/usr/bin/mkdir -p $phone && /var/jb/usr/bin/tar -C $phone -xf - && cd $phone && chmod 755 backup && DYLD_INSERT_LIBRARIES=/var/jb/usr/lib/libellekit.dylib ./backup ./agent.dylib /var/mobile/hisn-backup-test"
