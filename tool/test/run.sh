#!/bin/sh
# Host tests (macOS): the pure logic, then the real sources in throw-away folders that stand in for /var/jb.
# Ownership changes are only recorded and WebKit's preference is a file, so nothing on the Mac changes.
# The parts do not depend on each other and run at the same time: sh run.sh [part...]
cd "$(dirname "$0")" || exit 1
src="$(cd .. && pwd -P)"
version="$(sed -n "s/^Version: \([0-9.]*\).*/\1/p" "$src/../control")"
CC="xcrun --sdk macosx clang -fobjc-arc -framework Foundation"

# Folder and program of one part. The paths are compiled in, so every part builds its own.
build() {
set -e
mkdir -p "$T/tool" "$T/m/Library/Preferences" "$T/m/Library/Caches" "$T/tmp" "$T/dev"
cp "$src"/*.m "$src"/*.h "$T/tool"; cp -R "$src/../shared" "$T/shared"
J="$T/jb"; L="$J/usr/lib/TweakInject"; D="$J/Library/LaunchDaemons"; X="$J/usr/libexec"; I="$J/Library/dpkg/info"; E="$J/etc/hisn"; S="$T/m/Library/Preferences/com.yousef.hisn"
mkdir -p "$L" "$D" "$X" "$I" "$J/etc" "$J/basebin"
sed -i '' "s#/var/jb/#$J/#g; s#\"/var/jb\"#\"$J\"#g; s#/var/mobile/#$T/m/#g" "$T"/tool/*.[mh] "$T"/shared/hisn_policy.h
sed -i '' "s#@\"/var/containers/Shared/.*#@\"$T/dev\"#; s#@\"/private/var/protected/.*/#@\"$T/dev/#; s#@\"/private/var/db/diagnostics/#@\"$T/dev/#" "$T/tool/HDevice.m"
sed -i '' "s#@\"/private/var/tmp\", @\"/tmp\"#@\"$T/tmp\"#; s#HPathInside(path, @\"/private/var\")#HPathInside(path, @\"$T/run\")#; s#@\"/System\", @\"/usr\"#@\"$T/sys\", @\"/System\", @\"/usr\"#" "$T/tool/HScan.m"; mkdir "$T/caches" "$T/run" "$T/sys"; sed -i '' "s#@\"/private$T/m/Library/Caches\"#@\"$T/caches\"#" "$T/tool/HScan.m"
# without HISN_OS the answer is fixed: the version of the Mac that runs the tests must not change what they see
sed -i '' 's#sysctlString("kern.osproductversion")#(getenv("HISN_OS") ? @(getenv("HISN_OS")) : @"27.0")#' "$T/tool/HUtil.m"
# the build and the model of the Mac say nothing about an iPhone (and a build of a macOS beta would count as a beta)
sed -i '' 's#sysctlString("kern.osversion")#(getenv("HISN_BUILD") ? @(getenv("HISN_BUILD")) : @"20F66")#; s#sysctlString("hw.machine")#(getenv("HISN_MODEL") ? @(getenv("HISN_MODEL")) : @"iPhone14,7")#' "$T/tool/HUtil.m"
# only the processes that this part starts: the Mac's own (the web pages of an open Safari, a debug server) and those of the
# other parts, which run at the same time, would be counted
sed -i '' "s#^        if (p) out\[#        if (p \&\& [p hasPrefix:@\"$T/\"]) out[#" "$T/tool/HUtil.m"; grep -q 'if (p && ' "$T/tool/HUtil.m"
python3 -I - "$T" <<'P'
import re, sys
T = sys.argv[1]; f = T + '/tool/HPolicy.m'; s = open(f).read()
def sub(pat, new):
    global s
    s, n = re.subn(pat, lambda m: new, s, count=1, flags=re.S)
    assert n == 1, pat
# one file for each key: ldm, ldm-old, ldm-mark, ldm-old-mark, system
sub(r'static id globalPref\(.*?\n}\n', '''static const char *prefFile(NSString *k) {
    NSString *mark = [k hasPrefix:@"com.yousef."] ? @"-mark" : @"";
    return [k isEqual:@"LDMGlobalEnabled"] ? "%s/system" : [@"%s/ldm" stringByAppendingFormat:@"%%@%%@", [k hasSuffix:@"WKLockdownModeEnabled"] ? @"" : @"-old", mark].UTF8String;
}
static id globalPref(CFStringRef k) { return access(prefFile((__bridge NSString *)k), F_OK) ? nil : @YES; }
''' % (T, T))
sub(r'    CFPreferencesSetValue\([^;]*;', '    if (on) close(open(prefFile(key), O_CREAT | O_WRONLY, 0644)); else unlink(prefFile(key));')
# A helper that stops itself leaves our process group first: a stopped member can get the whole group a SIGHUP,
# which on GitHub's runners is also the group of the runner itself.
sub(r'if \(!CFPreferencesSynchronize[^;]*;', 'if (!access("%s/hang-after", F_OK)) { setpgid(0, 0); raise(SIGSTOP); }' % T)
sub(r'if \(setgroups\(1[^;]*;', '')
sub(r'if \(getuid\(\) != H_MOBILE[^}]*}', 'if (!access("%s/hang", F_OK)) { setpgid(0, 0); raise(SIGSTOP); }' % T)
assert 'CFPreferencesSetValue' not in s
open(f, 'w').write(s)
f = T + '/tool/HLockScreen.m'; s = open(f).read()   # one file for each setting that is off
sub(r'static int lockGet\(.*?\n}\n', '''static int lockGet(NSString *k) { return !access("%s/lock-broken", F_OK) ? 0 : access([@"%s/lock-" stringByAppendingString:k].UTF8String, F_OK) ? 1 : 2; }
''' % (T, T))
sub(r'static void lockSet\(.*?\n}\n', '''static void lockSet(NSString *k, BOOL on) {
    NSString *f = [@"%s/lock-" stringByAppendingString:k];
    if (!access("%s/lock-stuck", F_OK)) return;
    if (on) unlink(f.UTF8String); else close(open(f.UTF8String, O_CREAT | O_WRONLY, 0644));
}
''' % (T, T))
open(f, 'w').write(s)
f = T + '/tool/HAirDrop.m'; s = open(f).read()   # a file for the switch and one for the mark; the Mac has the same setting, which must stay as it is
# "change" becomes the settings file, and "restless" changes that one again and again: both after `apply` has read it
sub(r'static id readKey\(.*?\n}\n', '''static NSString *airFile(NSString *k) { return [k isEqual:kMark] ? @"%s/air-mark" : @"%s/air"; }
static id readKey(NSString *k) {
    rename("%s/change", "%s/m/Library/Preferences/com.yousef.hisn.plist"); if (!access("%s/restless", F_OK)) utimes("%s/m/Library/Preferences/com.yousef.hisn.plist", NULL);
    return !access("%s/air-number", F_OK) && ![k isEqual:kMark] ? @1 : access(airFile(k).UTF8String, F_OK) ? nil : @YES;
}
''' % (T, T, T, T, T, T, T))
sub(r'static BOOL writeKeys\(.*?\n}\n', '''static BOOL writeKeys(BOOL on) {
    if (!access("%s/air-stuck", F_OK)) return YES;
    for (NSString *k in @[kSwitch, kMark]) if (on) close(open(airFile(k).UTF8String, O_CREAT | O_WRONLY, 0644)); else unlink(airFile(k).UTF8String);
    return YES;
}
''' % T)
assert 'CFPreferences' not in s
open(f, 'w').write(s); open(T + '/sharingd', 'wb').write(b'x\0DisableAutoAccept\0y')
f = T + '/tool/HRestart.m'; s = open(f).read()   # what the kernel would say, as lines "pid state family"; without the file it says nothing
sub(r'static NSDictionary<NSNumber \*, NSNumber \*> \*states\(void\) {.*?\n}\n', '''static NSArray *kernel(int column) {
    NSString *t = [NSString stringWithContentsOfFile:@"%s/kernel" encoding:4 error:NULL];
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (NSString *l in [t componentsSeparatedByString:@"\\n"]) { NSArray *w = [l componentsSeparatedByString:@" "]; if (w.count == 3) d[@([w[0] intValue])] = @([w[column] intValue]); }
    return t ? (id)d : nil;
}
static NSDictionary *states(void) { static int n; if (n++ && !access("%s/opened", F_OK)) rename("%s/opened", "%s/kernel"); return (id)kernel(1); }
''' % (T, T, T, T))
sub(r'static uint64_t familyOf\(.*?\n}\n', 'static uint64_t familyOf(pid_t pid) { return [((NSDictionary *)kernel(2))[@(pid)] unsignedLongLongValue]; }\n')
open(f, 'w').write(s)
P
compile "$T/h"
set +e
}
compile() { $CC -w -include "$src/test/shim.h" -include sys/time.h "-DHISN_SHARINGD=\"$T/sharingd\"" -DH_TRUSTED_UID="$(id -u)" "-DHISN_VERSIONS=\"$T/versions\"" $2 "$T"/tool/*.m "$T"/shared/hisn_symcache.c "$T"/shared/hisn_verify.c -lsqlite3 -o "$1"; }
ok() { if eval "$2"; then :; else echo "FAIL: $1"; bad=1; fi; }
h() { rc=0; "$T/h" "$@" >"$T/out" 2>&1 || rc=$?; }
hj() { rc=0; "$T/h" "$@" --json >"$T/out" 2>"$T/err" || rc=$?; }
# js FILE CONDITION: d is the parsed file
js() { python3 -I -c 'import json, sys; d = json.load(open(sys.argv[1])); sys.exit(0 if eval(sys.argv[2]) else 1)' "$1" "$2" 2>/dev/null; }
mode() { stat -f %Lp "$1"; }
# symbols.conf with every function that shared/hisn_symcache.c looks for; `apply` removes it here, as it has another owner
symbols() { { echo "dsc=X n=18"; sed -n 's/^ *"\(__ZN.*\)",.*/1f0 \1/p' "$src/../shared/hisn_symcache.c"; printf '0 backup.files\n0 backup.restore\n'; } >"$E/symbols.conf"; }
libs() { for n in Web Media Fix; do touch "$L/Hisn$n.dylib" "$L/Hisn$n.plist"; done; }

p_logic() {
$CC -Wall -Wextra test_guard.m ../HGuard.m -o "$T/guard" && "$T/guard" || bad=1
printf 'x\0DisableAutoAccept\0y' >"$T/sharingd"   # not the Mac's own, which may not know the switch
xcrun --sdk macosx clang -c ../../shared/hisn_policy.c -o "$T/policy.o" && $CC -Wall -Wextra -Wno-format-extra-args "-DHISN_SHARINGD=\"$T/sharingd\"" "-DHISN_SYMCACHE_C=\"../../shared/hisn_symcache.c\"" test_core.m ../HCore.m "$T/policy.o" -o "$T/core" && "$T/core" || bad=1
n=$(grep -c '^        hook((void' ../../shared/hisn_imageio.c); ok "the number of image hooks in HCore.m ($n)" 'grep -q "IMAGE_HOOKS = $n " ../HCore.m'
}

p_harden() {
build; export HISN_LOG="$T/log"
# harden --fix: only packaged tweak files change
touch "$L/pkg.dylib" "$L/planted.dylib" "$D/planted.plist" "$D/pkg.plist" "$X/tool" "$L/hard" "$L/later"
ln "$L/hard" "$T/hard2"; ln -s /etc/hosts "$L/link"
mkdir "$L/sub"; touch "$L/sub/child"; chmod 777 "$L/sub"
chmod 666 "$L/sub/child" "$L"/*.dylib "$L/hard" "$L/later" "$D"/*.plist "$X/tool"
mkdir -p "$J/Library/MobileSubstrate"; ln -s "$L" "$J/Library/MobileSubstrate/DynamicLibraries"
printf '%s\n' "$L" "$J/Library/MobileSubstrate/DynamicLibraries/pkg.dylib" "$L/hard" "$L/later" "$L/link" "$L/sub" "$L/sub/child" "$D/pkg.plist" "$X/tool" >"$I/a.list"
printf '%s\n' "$L/planted.dylib" >"$I/evil.list"; chmod 666 "$I/evil.list"   # a list others can write is not trusted
h harden --check; ok "check reports, changes nothing" '[ $rc = 3 ] && [ ! -s "$HISN_LOG" ] && [ "$(mode "$L/pkg.dylib")" = 666 ]'
ok "planted file is explained" 'grep -q "planted.dylib.*not part of an installed package" "$T/out"'
hj harden --check
ok "codes" 'js "$T/out" "{f[\"path\"].split(\"/\")[-1]: f[\"skip_code\"] for f in d[\"files\"]}.items() >= {\"planted.dylib\": \"not_packaged\", \"hard\": \"hard_links\", \"pkg.dylib\": \"\"}.items() and d[\"summary\"][\"fixable\"] > 2 and d[\"summary\"][\"manual\"] > 2 and sum(d[\"summary\"].values()) == len(d[\"files\"]) and all(f[\"reason_code\"] in (\"owner\", \"writable\", \"owner_writable\") and bool(f[\"skipped\"]) == bool(f[\"skip_code\"]) for f in d[\"files\"])"'
h harden --fix
ok "packaged tweak fixed" '[ "$(mode "$L/pkg.dylib")" = 644 ] && grep -q "^0 pkg.dylib" "$HISN_LOG" && grep -q "^0 link" "$HISN_LOG"'
ok "planted and privileged files untouched" '! grep -Eq "planted|pkg.plist|tool|hard|LaunchDaemons|libexec|hosts" "$HISN_LOG" && [ "$(mode "$D/planted.plist")$(mode "$D/pkg.plist")$(mode "$X/tool")$(mode "$L/planted.dylib")" = 666666666666 ]'
# undo: identity, hard links, order
: >"$HISN_LOG"; rm "$L/later"; echo new >"$L/later"; chmod 600 "$L/later"; ln "$L/pkg.dylib" "$T/extra"
h harden --undo
ok "replaced file left alone" 'grep -q "later: was replaced since" "$T/out" && [ "$(mode "$L/later")" = 600 ]'
ok "hard-linked file left alone" 'grep -q "pkg.dylib: has several hard links" "$T/out" && [ "$(mode "$L/pkg.dylib")" = 644 ]'
ok "children before parents" '[ "$(grep -n " child$" "$HISN_LOG" | cut -d: -f1)" -lt "$(grep -n " sub$" "$HISN_LOG" | cut -d: -f1)" ]'
rm "$T/extra"; h harden --undo; ok "undo restores the rest, and has forgotten the replaced file" '[ $rc = 0 ] && [ "$(mode "$L/pkg.dylib")" = 666 ] && [ ! -e "$E/perms-backup.plist" ]'
# a file that is not what its package installed
line() { echo "$(md5 -q "$L/$1")  ${L#/}/$1"; }
touch "$L/$(printf 'e\033[31m')"; { line sub/child; line pkg.dylib; } >"$I/a.md5sums"; echo other >"$L/pkg.dylib"; h harden --fix
ok "changed file left alone" 'grep -q "pkg.dylib.*differs from what its package installed" "$T/out" && [ "$(mode "$L/pkg.dylib")$(mode "$L/sub/child")" = 666644 ]'
echo "00000000000000000000000000000000  ${L#/}/pkg.dylib" >"$I/z.md5sums"; { line sub/child; line pkg.dylib; } >"$I/a.md5sums"
h harden --check; ok "an old sum of another package does not hide the right one" '! grep -q "pkg.dylib.*differs" "$T/out"'; rm "$I/z.md5sums"
export HISN_SWAP=pkg.dylib; h harden --fix; ok "a file that changes while it is being fixed gets its old state back" '[ $rc = 1 ] && grep -q "not changed: .*pkg.dylib.*differs" "$T/out" && [ "$(mode "$L/pkg.dylib")" = 666 ]'; unset HISN_SWAP
ok "no control codes from file names" 'grep -q "e .31m" "$T/out" && ! grep -q "$(printf "\033")" "$T/out"'
# backup: damaged, and larger than 4 MB
echo junk >"$E/perms-backup.plist"; : >"$HISN_LOG"
h harden --undo; ok "undo says that the backup is damaged" '[ $rc = 1 ] && grep -q "is damaged" "$T/out"'
h harden --fix; ok "fix keeps a damaged backup and changes nothing" '[ $rc = 1 ] && [ "$(cat "$E/perms-backup.plist")" = junk ] && [ ! -s "$HISN_LOG" ]'
rm "$E/perms-backup.plist"
python3 -I - "$L/sub" "$I/a.list" <<'P'
import os, sys
d = sys.argv[1] + '/' + '&' * 200; os.mkdir(d); names = [d + '/' + '&' * 200 + str(i) for i in range(2200)]
for n in names: os.close(os.open(n, os.O_CREAT, 0o644))
open(sys.argv[2], 'a').write('\n'.join([d] + names) + '\n')
P
h harden --fix; ok "a backup of more than 4 MB" '[ "$(stat -f %z "$E/perms-backup.plist")" -gt 4194304 ]'
h harden --undo; ok "undo restores thousands of files" '[ $rc = 0 ] && [ "$(sed -n "s/^Restored \([0-9]*\) .*/\1/p" "$T/out")" -gt 2200 ]'

# SSH, as sshd reads its files
mkdir -p "$J/usr/sbin" "$J/etc/ssh/d"; touch "$J/usr/sbin/sshd"
ssh_() { printf "$1" >"$J/etc/ssh/sshd_config"; hj harden --check; ok "ssh: $1" "js \"\$T/out\" \"[r['id'] for r in d['access_risks'] if r['id'].startswith('ssh')] == $2\""; }
printf 'PasswordAuthentication no\n' >"$J/etc/ssh/d/a.conf"
ssh_ '' "['ssh_password']"; ssh_ 'PasswordAuthentication no\nPermitRootLogin without-password\n' "[]"
ssh_ 'PasswordAuthentication "yes"\nPermitRootLogin "yes"\n' "['ssh_password', 'ssh_root_login']"
ssh_ 'passwordauthentication=no\nPasswordAuthentication yes\n' "[]"; ssh_ 'Include d/*.conf\nPasswordAuthentication yes\n' "[]"
ssh_ 'PasswordAuthentication yes\nInclude d/*.conf\n' "['ssh_password']"; ssh_ 'PasswordAuthentication no\nInclude d/none*\nInclude sshd_config\n' "[]"
ssh_ 'UsePAM yes\nPasswordAuthentication no\n' "['ssh_password']"; ssh_ 'UsePAM yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\n' "[]"
ssh_ 'PasswordAuthentication no\nMatch User mobile\n  PasswordAuthentication yes\n  PermitRootLogin yes\n' "['ssh_password', 'ssh_root_login']"
ssh_ 'Match User x\nPasswordAuthentication no\n' "['ssh_password']"; ssh_ 'Match all\nPasswordAuthentication no\n' "[]"
# the password that everybody knows, and a program that can control others
risks() { hj harden --check; ok "harden: $1" "js \"\$T/out\" \"[r['id'] for r in d['access_risks']] == $2\""; }
printf 'root:/smx7MYTQIi2M:0:0::0:0:x:/:/bin/sh\nmobile:other:501:501::0:0:x:/:/bin/sh\n' >"$J/etc/master.passwd"; risks "default password of root" "['default_password_root']"
printf 'root:other:0:0::0:0:x:/:/bin/sh\nmobile:/smx7MYTQIi2M:501:501::0:0:x:/:/bin/sh\n' >"$J/etc/master.passwd"; risks "default password of mobile" "['default_password_mobile']"; rm "$J/etc/master.passwd"
echo 'int main(void) { sleep(20); }' >"$T/s.c"; $CC -w -include unistd.h "$T/s.c" -o "$T/debugserver"; "$T/debugserver" & p=$!; sleep 0.5; risks "a debug server" "['debug_server']"; kill $p; wait $p 2>/dev/null; risks "no debug server" "[]"

# check
printf 'hello world, plain text' >"$T/plain"; ln -s "$T/plain" "$T/plain.link"
h check "$T/plain"; ok "check: other type" '[ $rc = 0 ] && grep -q "not inspected" "$T/out"'
python3 -I - "$T/bad.ttf" <<'P'
import struct, sys   # smallest font with one instruction, the undocumented 0x8F
open(sys.argv[1], 'wb').write(struct.pack('>IHHHH4sIII', 0x10000, 1, 16, 0, 0, b'fpgm', 0, 28, 1) + b'\x8f\0\0\0')
P
h check "$T/plain" "$T/bad.ttf"; ok "check: bad font rejected" '[ $rc = 3 ] && grep -q "bad.ttf: REJECTED" "$T/out"'
h check "$T/plain.link"; ok "check: link refused" '[ $rc = 1 ] && grep -q "plain.link is a symbolic link" "$T/out"'
h check "$T/none"; ok "check: missing file" '[ $rc = 1 ]'
h check; ok "check: usage" '[ $rc = 2 ]'
h --help; ok "help is not an error" '[ $rc = 0 ] && grep -q "^Exit codes" "$T/out"'
h version; ok "version alone" '[ $rc = 0 ] && grep -qx "hisnctl [0-9.]*" "$T/out"'
e="$T/$(printf 'x\033[2Jy')"; cp "$T/plain" "$e"; h check "$e"; ok "check: no escape byte from a file name" '[ $rc = 0 ] && grep -qF "x?[2Jy: " "$T/out" && ! grep -q "$(printf "\033")" "$T/out"'
}

p_policy() {
build; compile "$T/h2" -DH_TRUSTED_UID=12345 & other=$!
# lockdown preference
h level 4; ok "level 4 sets the key" '[ -e "$T/ldm" ]'
touch "$T/system"; rm "$T/ldm"; h level 4; ok "key set under system Lockdown Mode, which may end later" '[ $rc = 0 ] && [ -e "$T/ldm" ]'
h level 1; ok "key cleared under system Lockdown Mode" '[ ! -e "$T/ldm" ]'
rm "$T/system"; h level 4; echo junk >"$S.plist"
h disable; ok "kill switch lifts lockdown with broken settings" '[ ! -e "$T/ldm" ] && [ -e "$J/etc/hisn/disabled" ]'
symbols; h apply; ok "broken settings: WebKit's functions are searched all the same" '[ $rc = 1 ] && [ ! -e "$E/symbols.conf" ]'
rm "$S.plist"; h enable; h level 4; h cleanup; ok "cleanup" '[ $rc = 0 ] && [ ! -e "$T/ldm" ]'
touch "$T/ldm"; h level 4; h cleanup; ok "a key set by the user stays" '[ -e "$T/ldm" ]'; rm "$T/ldm"
ln -sf "$T/e" "$S.plist"; h apply; ok "linked settings refused" '[ $rc = 1 ]'; rm "$S.plist"
# a stopped helper and a held lock must not hang
touch "$T/hang"; t=$(date +%s); h level 4; t=$(($(date +%s) - t)); ok "stopped helper ends ($t s)" '[ $rc = 1 ] && [ $t -le 14 ]'
ok "level 4 without lockdown is not called complete" 'grep -q "level 4 is NOT complete" "$T/out" && grep -q "^web.native_lockdown=0" "$E/policy.conf"'
plutil -create xml1 "$S.plist"; plutil -insert level -integer 4 "$S.plist"; h apply; h report; ok "report: says what iOS did not accept" 'grep -qx "unapplied web.native_lockdown airdrop.ask" "$T/out"'; rm "$T/hang"
python3 -I -c 'import fcntl,sys,time; f=open(sys.argv[1],"r+"); fcntl.flock(f,fcntl.LOCK_EX); time.sleep(9)' "$J/etc/hisn/.lock" & sleep 1
t=$(date +%s); h apply; t=$(($(date +%s) - t)); ok "held lock gives up ($t s)" '[ $rc = 1 ] && [ $t -le 8 ] && grep -q "still working" "$T/out"'


# iOS 15 has no lockdown of web pages, and nothing is missing there
export HISN_OS=15.8.3; h cleanup; h level 4; hj status; ok "iOS 15: no lockdown key" '[ ! -e "$T/ldm" ] && js "$T/out" "d[\"applied\"]"'; unset HISN_OS
symbols; h apply; ok "WebKit functions of another iOS version are forgotten" '[ ! -e "$E/symbols.conf" ]'
# WebKit's key has another name before 16.4. Hisn sets the one of this version, and removes one that it set earlier.
export HISN_OS=16.3.1; h cleanup; h level 4; hj status; ok "iOS 16.3: the old key" '[ -e "$T/ldm-old" ] && [ ! -e "$T/ldm" ] && js "$T/out" "d[\"applied\"]"'
export HISN_OS=16.4; hj status; ok "iOS 16.4 does not read the old key" 'js "$T/out" "not d[\"applied\"]"'
h apply; ok "after an update to 16.4: the new key only" '[ -e "$T/ldm" ] && [ ! -e "$T/ldm-old" ]'
export HISN_OS=16.0; plutil -remove lockdown_key "$E/state.plist"; h apply; ok "the wrong key for 16.0 is replaced" '[ -e "$T/ldm-old" ] && [ ! -e "$T/ldm" ]'
touch "$T/ldm"; h level 1; ok "a key that Hisn did not set stays" '[ -e "$T/ldm" ] && [ ! -e "$T/ldm-old" ]'; rm "$T/ldm"; unset HISN_OS
# the preference disappears; the next apply sets it, and pages opened before that are old
h level 4; hj status; ok "status: level 4 applied" 'js "$T/out" "d[\"applied\"]"'; rm "$T/ldm"; touch -t 202001010000 "$E/policy.conf"
hj status; ok "status: lockdown preference gone" 'js "$T/out" "not d[\"applied\"]"'
h apply; ok "apply sets it again" '[ -e "$T/ldm" ] && [ "$(stat -f %m "$E/policy.conf")" -gt "$(($(date +%s) - 60))" ]'
# written while the clock was ahead
touch -t 203001010000 "$E/policy.conf"; h apply; ok "a time to come is corrected" '[ "$(stat -f %m "$E/policy.conf")" -le "$(date +%s)" ]'
# the jailbreak was removed at level 4 and installed again: WebKit's key and the mark next to it are still there
rm -r "$E"; mkdir "$E"; h apply; ok "after the jailbreak was removed: level 4 is still ours" '[ $rc = 0 ] && [ -e "$T/ldm" ] && [ -e "$T/ldm-mark" ] && grep -q "<true/>" "$E/state.plist"'
rm -r "$E"; mkdir "$E"; h level 2; ok "after the jailbreak was removed: level 2 ends it" '[ $rc = 0 ] && [ ! -e "$T/ldm" ] && [ ! -e "$T/ldm-mark" ]'
h level 4; rm -r "$E"; mkdir "$E"; h cleanup; ok "after the jailbreak was removed: cleanup ends it" '[ $rc = 0 ] && [ ! -e "$T/ldm" ] && [ ! -e "$E/state.plist" ]'
touch "$T/ldm"; rm -rf "$E"; mkdir "$E"; h level 1; ok "after the jailbreak was removed: a key set by the user stays" '[ $rc = 0 ] && [ -e "$T/ldm" ]'; rm "$T/ldm"
# a state file that says no, although the mark is there: from another /var/jb
h level 4; plutil -replace native_lockdown_set_by_hisn -bool NO "$E/state.plist"; h level 1; ok "the mark counts more than the state file" '[ $rc = 0 ] && [ ! -e "$T/ldm" ] && [ ! -e "$T/ldm-mark" ]'
# no state file and no answer: no false success
h level 4; rm -r "$E"; mkdir "$E"; touch "$T/hang"; h cleanup; ok "cleanup without an answer is an error" '[ $rc = 1 ] && grep -q "cannot read the Lockdown Mode setting" "$T/out"'
rm "$T/hang"; h cleanup; ok "cleanup after that" '[ $rc = 0 ] && [ ! -e "$T/ldm" ] && [ ! -e "$T/ldm-mark" ] && [ ! -e "$E/state.plist" ]'
# the helper stops after it wrote the key, and so does the one that should undo it
touch "$T/hang-after"; h level 4; ok "stopped after writing: still ours" '[ $rc = 1 ] && grep -q "NOT complete" "$T/out" && grep -q "<true/>" "$E/state.plist"'
rm "$T/hang-after"; h level 1; ok "stopped after writing: the next run ends it" '[ $rc = 0 ] && [ ! -e "$T/ldm" ] && [ ! -e "$T/ldm-mark" ]'; h level 4
ok "cleanup leaves no state" 'h cleanup; [ $rc = 0 ] && [ ! -e "$E/state.plist" ]'
# a policy.conf that the libraries would not believe counts as none, and `apply` writes it again
valid() { js "$T/out" "d[\"policy_file_valid\"] is $1 and d[\"applied\"] is $1 and d[\"policy\"][\"level\"] == \"$2\""; }
h level 3; hj status; ok "policy file: good" 'valid True 3'
for m in 664 646; do chmod $m "$E/policy.conf"; hj status; ok "policy file: writable by others ($m)" 'valid False 1'; h apply; hj status; ok "policy file: apply writes it again ($m)" '[ $rc = 0 ] && valid True 3 && [ "$(mode "$E/policy.conf")" = 644 ]'; done
wait $other; rc=0; "$T/h2" status --json >"$T/out" 2>/dev/null; ok "policy file: of another owner" 'valid False 1'
i=$(stat -f %i "$E/policy.conf"); "$T/h2" apply >/dev/null 2>&1; ok "policy file: of another owner is written again" '[ "$(stat -f %i "$E/policy.conf")" != $i ]'
rm "$S.plist"; echo junk >"$E/policy.conf"; hj status; ok "policy file: damaged, and there are no settings" 'valid False 1'; h apply; hj status; ok "policy file: apply repairs it" 'valid True 1'
# Siri and Today View on the lock screen
off() { ls "$T" | grep -c '^lock-allow'; }
rm -f "$T"/lock-allow*   # left from the tests that remove the jailbreak at level 4: what is not recorded counts as the user's choice
h level 4; ok "lock screen: level 4 turns both off" '[ $rc = 0 ] && [ "$(off)" = 2 ]'
h level 1; h level 4; ok "lock screen: says so" 'grep -q "off while the device is locked" "$T/out"'; h apply; ok "lock screen: nothing to do the second time" '! grep -q "Siri" "$T/out"'
rm "$T/lock-allowAssistantWhileLocked"; hj status; ok "lock screen: turned on elsewhere" 'js "$T/out" "not d[\"applied\"]"'; h apply; ok "lock screen: apply repairs it" '[ "$(off)" = 2 ]'
h level 2; ok "lock screen: level 2 gives both back" '[ $rc = 0 ] && [ "$(off)" = 0 ]'
touch "$T/lock-allowAssistantWhileLocked"; h level 4; h level 1; ok "lock screen: what the user turned off stays off" '[ "$(off)" = 1 ] && [ -e "$T/lock-allowAssistantWhileLocked" ]'; rm "$T/lock-allowAssistantWhileLocked"
h level 4; h disable; ok "lock screen: the kill switch gives both back" '[ $rc = 0 ] && [ "$(off)" = 0 ]'; h enable; ok "lock screen: off again" '[ "$(off)" = 2 ]'
touch "$T/lock-stuck"; h cleanup; ok "lock screen: a cleanup that failed is an error and is not forgotten" '[ $rc = 1 ] && grep -q allowAssistantWhileLocked "$E/state.plist"'
rm "$T/lock-stuck"; h cleanup; ok "lock screen: cleanup" '[ $rc = 0 ] && [ "$(off)" = 0 ] && [ ! -e "$E/state.plist" ]'
touch "$T/lock-broken"; h level 4; ok "lock screen: no false promise" '[ $rc = 1 ] && grep -q "NOT complete: Siri" "$T/out" && grep -q "^lock.screen=0" "$E/policy.conf"'; rm "$T/lock-broken"
h level 1; h cleanup
# AirDrop asks before every file
air() { ls "$T" | grep -c '^air'; }
h level 1; ok "airdrop: level 1 leaves it alone" '[ "$(air)" = 0 ]'
h level 2; ok "airdrop: level 2 turns it on" '[ $rc = 0 ] && [ -e "$T/air" ] && [ -e "$T/air-mark" ] && grep -q "asks before every file" "$T/out" && grep -q "^airdrop.ask=1" "$E/policy.conf"'
h level 4; ok "airdrop: nothing to do the second time" '[ $rc = 0 ] && ! grep -q AirDrop "$T/out"'
rm "$T/air" "$T/air-mark"; hj status; ok "airdrop: turned off elsewhere" 'js "$T/out" "not d[\"applied\"]"'; h apply; ok "airdrop: apply repairs it" '[ $rc = 0 ] && [ "$(air)" = 2 ]'; hj status; ok "airdrop: applied again" 'js "$T/out" "d[\"applied\"]"'
h level 1; ok "airdrop: level 1 gives it back" '[ $rc = 0 ] && [ "$(air)" = 0 ] && grep -q "restored to your previous setting" "$T/out"'
touch "$T/air"; h level 2; hj status; ok "airdrop: what the user turned on is the user's" '[ ! -e "$T/air-mark" ] && js "$T/out" "d[\"applied\"]"'; h level 1; ok "airdrop: and stays on" '[ $rc = 0 ] && [ -e "$T/air" ]'; rm "$T/air"
touch "$T/air-number"; h level 2; ok "airdrop: a number means nothing to iOS" '[ $rc = 1 ] && grep -q "NOT complete: AirDrop" "$T/out"'; rm "$T/air-number"; h level 1; h level 2
h disable; ok "airdrop: the kill switch gives it back" '[ $rc = 0 ] && [ "$(air)" = 0 ]'; h enable; ok "airdrop: on again" '[ "$(air)" = 2 ]'
rm "$E/state.plist"; h cleanup; ok "airdrop: cleanup knows its own mark without the state file" '[ $rc = 0 ] && [ "$(air)" = 0 ]'
h level 2; touch "$T/air-stuck"; h cleanup; ok "airdrop: a cleanup that failed is an error" '[ $rc = 1 ] && [ -e "$T/air-mark" ]'; rm "$T/air-stuck"; h cleanup; ok "airdrop: the next one works" '[ $rc = 0 ] && [ "$(air)" = 0 ]'
touch "$T/air-stuck"; h level 2; ok "airdrop: no false promise" '[ $rc = 1 ] && grep -q "NOT complete: AirDrop" "$T/out" && grep -q "^airdrop.ask=0" "$E/policy.conf"'; rm "$T/air-stuck"
echo other >"$T/sharingd"; h level 2; ok "airdrop: iOS without the switch is not a failure" '[ $rc = 0 ] && [ "$(air)" = 0 ] && grep -q "has no setting" "$T/out" && grep -q "^airdrop.ask=0" "$E/policy.conf"'; hj status; ok "airdrop: and no apply is requested" 'js "$T/out" "d[\"applied\"]"'; h report; ok "airdrop: the report says so" 'grep -qx "unapplied airdrop.ask" "$T/out"'; printf 'x\0DisableAutoAccept\0' >"$T/sharingd"
# a mark alone, left when something else removed the switch, would claim what the user sets later
h level 1; touch "$T/air-mark" "$T/air-stuck"; h apply; ok "airdrop: a mark that stays is an error" '[ $rc = 1 ]'; rm "$T/air-stuck"; h apply; ok "airdrop: a mark without the switch is removed" '[ $rc = 0 ] && [ "$(air)" = 0 ]'
touch "$T/air"; h level 2; h level 1; h cleanup; ok "airdrop: what the user sets after that stays" '[ $rc = 0 ] && [ -e "$T/air" ]'; rm "$T/air"
# levels and settings that differ from them
set_() { python3 -I -c 'import plistlib, sys; plistlib.dump(eval(sys.argv[2]), open(sys.argv[1], "wb"))' "$S.plist" "$1"; }
set_ '{"level": 1, "web_webgl": False, "exclude": "a.b", "web_future": 1}'; h apply
hj status; ok "status: applied" 'js "$T/out" "d[\"applied\"] and d[\"kill_reason\"] == \"\" and d[\"ios\"] and d[\"model\"] and not d[\"tested\"] and d[\"dylibs\"][\"HisnFix\"] is False and d[\"version\"] == \"$version\""'
# whether this version is confirmed: the same function as in Settings
devices() { mkdir -p "$J/usr/share/hisn"; c=''; for cpu in arm64 arm64e; do c="$c{\"ios\": \"16.5\", \"cpu\": \"$cpu\", \"hisn\": \"$1\", \"developer\": \"$1\", \"confirmed\": true},"; done; echo "{\"devices\": [${c%,}]}" >"$J/usr/share/hisn/devices.json"; }
support() { h status; ok "status: $1" "grep -qE '^iOS 16\.5 arm64e?: $2\$' \"\$T/out\""; hj status; ok "status: tested when $1" "js \"\$T/out\" \"d['tested'] is $3\""; }
export HISN_OS=16.5
devices "$version"; support "confirmed by the developer" "confirmed, tested by the developer" True
devices 0.9; support "confirmed with an older Hisn" "confirmed with Hisn 0\.9, not with this version" False
rm "$J/usr/share/hisn/devices.json"; support "not confirmed" "not confirmed" False
unset HISN_OS
set_ '{"level": 2, "web_webgl": True, "exclude": "a.b", "web_future": 1}'
hj status; ok "status: settings not applied yet" 'js "$T/out" "not d[\"applied\"]"'; h status; ok "status says so" 'grep -q "NOT up to date with your settings" "$T/out"'
h level 2; ok "level names what it removed" '[ $rc = 0 ] && grep -q "web\.webgl=1 was removed" "$T/out" && ! grep -q "exclude.*was removed" "$T/out"'
ok "level removes only known keys" 'python3 -I -c "import plistlib, sys; assert plistlib.load(open(sys.argv[1], \"rb\")) == {\"level\": 2, \"exclude\": \"a.b\", \"web_future\": 1}" "$S.plist"'
hj status; ok "applied after level" 'js "$T/out" "d[\"applied\"]"'
# settings that change while `apply` is running: launchd may not start it again for them
set_ '{"level": 3}'; mv "$S.plist" "$T/later"; h level 1; set_ '{"level": 2}'; mv "$T/later" "$T/change"; h apply; hj status
ok "apply: a change in the meantime" '[ ! -e "$T/change" ] && js "$T/out" "d[\"applied\"] and d[\"policy\"][\"level\"] == \"3\""'
touch "$T/restless"; h apply; ok "apply: ends although the settings never rest" '[ $rc = 0 ] && [ "$(grep -c "^Policy written" "$T/out")" = 4 ]'; rm "$T/restless"
h apply; ok "apply: once is enough when nothing changes" '[ "$(grep -c "^Policy written" "$T/out")" = 1 ]'; h level 2
# a file of 200 bytes whose text would have gigabytes
python3 -I - "$S.plist" <<'P'
import struct, sys
o = [b'\xd1\1\2', b'Wweb_jit'] + [bytes([0xa2, i + 3, i + 3]) for i in range(50)] + [b'Qx']; d = b'bplist00'; at = []
for x in o: at.append(len(d)); d += x
open(sys.argv[1], 'wb').write(d + bytes(at) + b'\0' * 6 + b'\1\1' + struct.pack('>QQQ', len(o), 0, len(d)))
P
rc=0; perl -e 'alarm 10; exec @ARGV' "$T/h" level 2 >"$T/out" 2>&1 || rc=$?; ok "level: nested settings" '[ $rc = 0 ] && grep -q "web\.jit=(not valid) was removed" "$T/out"'
h disable; hj status; ok "kill reason: manual" 'js "$T/out" "d[\"kill_reason\"] == \"manual\""'
echo "automatic: test" >"$E/disabled"; hj status; ok "kill reason: automatic" 'js "$T/out" "d[\"kill_reason\"] == \"automatic\""'
}

p_audit() {
build
db="$(sed -n 's/^#define H_DB *@"\(.*\)".*/\1/p' "$T/tool/HUtil.h")"; mkdir -p "$(dirname "$db")"; cp "$src/../db/hisn-db.json" "$db"
libs
# Every row of the table by iOS version in docs/COVERAGE.md must be what the tool says
grep -E '^\| [0-9.]+ \| [0-9]+ \| [0-9]+ \|' "$src/../docs/COVERAGE.md" >"$T/rows"; ok "audit: the table was found" '[ "$(wc -l <"$T/rows")" -ge 4 ]'
while read -r _ v _ open _ exp _ rest; do for l in 1 2 3 4; do
  export HISN_OS="$v"; h level $l; symbols; hj audit
  want="$(echo "$rest" | cut -d'|' -f$l | tr -dc '0-9 /' | awk '{print $1, $3, $5, $6, $8, $10, $11+0}')"
  got="$(python3 -I -c 'import json, sys
d = json.load(open(sys.argv[1])); g = d["groups"]; w = ("blocked", "repaired", "reduced")
print(d["open"] + d["presumed_open"], d["exploited_and_not_fixed"], *(len(g[s]) for s in w), *(sum(c["exploited"] for c in g[s]) for s in w), len(g["general"]))' "$T/out")"
  ok "audit: iOS $v level $l: the tool says $got, docs/COVERAGE.md $open $exp $want" '[ "$got" = "$open $exp $want" ]'
done; done <"$T/rows"
export HISN_OS=17.4; hj audit; ok "audit: every mitigation has its word" 'js "$T/out" "d[\"mitigations\"][\"WEB_WEBGL_OFF\"] == \"active\" and d[\"mitigations\"][\"IMG_TYPE_ALLOWLIST\"] == \"ios\""'
all="$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["counts"]["blocked"])' "$T/out")"
rm "$E/symbols.conf"; hj audit; ok "audit: WebKit functions not found" 'js "$T/out" "d[\"mitigations\"][\"WEB_WEBGL_OFF\"] == d[\"mitigations\"][\"WEB_WEBRTC_OFF\"] == \"symbols\" and d[\"mitigations\"][\"WEB_JIT_OFF\"] == \"active\" and 0 < d[\"counts\"][\"blocked\"] < $all - 10 and not [c for c in d[\"groups\"][\"blocked\"] if c[\"mitigations\"] == [\"WEB_WEBGL_OFF\"]]"'
h audit; ok "audit: says so" 'grep -q "Not available on this iOS build.*WEB_WEBGL_OFF" "$T/out"'
touch "$J/basebin/.safe_mode"; hj audit; ok "audit: safe mode turns off the libraries, not the lockdown preference" 'js "$T/out" "d[\"mitigations\"][\"WEB_LDM_NATIVE\"] == \"active\" and d[\"mitigations\"][\"IMG_VERIFY_WEBP\"] == \"library\""'; rm "$J/basebin/.safe_mode"
rm "$T/ldm"; hj audit; ok "audit: lockdown preference not set" 'js "$T/out" "d[\"mitigations\"][\"WEB_LDM_NATIVE\"] == \"preference\""'
rm "$L/HisnFix.plist"; hj audit; ok "audit: a library without its filter is not loaded" 'js "$T/out" "d[\"mitigations\"][\"NET_TLS_LEAF\"] == \"library\""'
symbols; export HISN_OS=17.0; sed -i '' /webGL2/d "$E/symbols.conf"; hj audit; ok "audit: from 17.0 one switch covers both WebGL versions, and iOS denies IOKit itself" 'js "$T/out" "d[\"mitigations\"][\"WEB_WEBGL_OFF\"] == d[\"mitigations\"][\"WEB_SANDBOX_IOKIT\"] == \"active\""'
export HISN_OS=15.8.3; hj audit; ok "audit: iOS 15 has no IOKit switch, and WebGL has two" 'js "$T/out" "d[\"mitigations\"][\"WEB_WEBGL_OFF\"] == \"symbols\" and d[\"mitigations\"][\"WEB_SANDBOX_IOKIT\"] == \"ios\""'
export HISN_OS=16.5; symbols; h level 3; h audit; ok "audit: general hardening has its own group and is not called mitigated" 'grep -q "^General hardening only (not counted" "$T/out" && grep -q "^Mitigated (harder to exploit, not fixed):" "$T/out"'
h audit; ok "audit: wording" 'grep -q "are not fixed in this iOS version" "$T/out" && ! grep -qi "are open" "$T/out" && grep -q "not present in this iOS version" "$T/out"'
h level 2; hj audit; ok "audit: AirDrop asks" 'js "$T/out" "d[\"mitigations\"][\"AIRDROP_ASK\"] == \"active\""'
echo other >"$T/sharingd"; h level 2; hj audit; ok "audit: AirDrop has no such switch, so nothing is claimed" '[ $rc = 0 ] && js "$T/out" "d[\"mitigations\"][\"AIRDROP_ASK\"] != \"active\" and not [c for s in (\"blocked\", \"repaired\", \"reduced\") for c in d[\"groups\"][s] if c[\"mitigations\"] == [\"AIRDROP_ASK\"]]"'
rm "$L"/*.dylib; h level 2; hj audit; ok "audit: nothing without the libraries" 'js "$T/out" "d[\"counts\"][\"blocked\"] == d[\"counts\"][\"repaired\"] == d[\"counts\"][\"reduced\"] == d[\"counts\"][\"general\"] == 0"'
for t in '{"cves": []}' '{"cves": 5}' '{}' '{"cves": ['; do echo "$t" >"$db"; h audit; ok "audit: a database without entries is an error: $t" '[ $rc = 1 ] && grep -q "cannot load the database" "$T/out"'; done
}

p_verify() {
build; export HISN_OS=16.5
# verify: stand-in processes with the names of real ones, and stand-in libraries
cp "$src/../media/HisnMedia.plist" "$L"; mkdir -p "$J/basebin"
web2='jit=off;features=ok;off=3;extras=8;pdf=off;iokit=denied;xslt=off;types=1;hooks=7;policy=file;us=80'
lib() { mkdir -p "$(dirname "$1")"; echo "__attribute__((used)) volatile char a[256] = \"$2\", b[24] = \"HISNIMG1:3\";" >"$T/w.c"; $CC -dynamiclib "$T/w.c" -o "$1"; }
lib "$L/HisnWeb.dylib" "HISNWEB1:$web2"
lib "$T/bad/HisnWeb.dylib" "HISNWEB1:$(echo "$web2" | sed 's/iokit=denied;xslt=off/iokit=UNAVAILABLE;xslt=UNAVAILABLE/; s/us=80/us=8000000000000000000000000000000000/')"
lib "$T/two/HisnWeb.dylib" "HISNWEB1:$(echo "$web2" | sed 's/types=1/types=2/')"
lib "$T/def/HisnWeb.dylib" "HISNWEB1:$(echo "$web2" | sed 's/policy=file/policy=default/')"
lib "$L/HisnMedia.dylib" "HISNMED1:types=2;hooks=7;msg=2;policy=file;us=9"
lib "$L/HisnFix.dylib" "HISNFIX1:tls=1,2;glyph=wait,0;us=5"; lib "$T/wait/HisnFix.dylib" "HISNFIX1:tls=wait,0;glyph=1,3;us=5"; lib "$T/fail/HisnFix.dylib" "HISNFIX1:tls=-1,0;us=5"; lib "$T/off/HisnFix.dylib" "HISNFIX1:tls=0,0;glyph=0,0;us=0"
lib "$J/basebin/systemhook.dylib" x; TLS="$T/x/usr/lib/libboringssl.dylib"; lib "$TLS" x
echo 'int main(int c, char **v) { for (int i = 1; i < c; i++) if (!strcmp(v[i], "rwx")) mmap(0, 1 << 20, 7, 0x1802, -1, 0); else if (!dlopen(v[i], 2)) puts(dlerror()); sleep(90); }' >"$T/p.c"
echo '<plist version="1.0"><dict><key>com.apple.security.get-task-allow</key><true/></dict></plist>' >"$T/e.plist"
$CC -w -include dlfcn.h -include string.h -include stdio.h -include sys/mman.h -include unistd.h "$T/p.c" -o "$T/p"; mkdir "$T/closed"; cp "$T/p" "$T/closed/com.apple.WebKit.WebContent"; codesign -f -s - -o runtime "$T/closed/com.apple.WebKit.WebContent" 2>/dev/null; codesign -f -s - --entitlements "$T/e.plist" "$T/p" 2>/dev/null
lib "$T/three/HisnWeb.dylib" "HISNWEB1:$(echo "$web2" | sed 's/off=3;extras=8/off=5;extras=8;shared=off/')"
lib "$T/unshared/HisnWeb.dylib" "HISNWEB1:$(echo "$web2" | sed 's/off=3;extras=8/off=5;extras=8;shared=UNAVAILABLE/')"
W="$T/com.apple.WebKit.WebContent"; cp "$T/p" "$W"; cp "$T/p" "$T/IMTranscoderAgent"
for n in tlsyes tlswait tlsfail tlsoff tlsnone tlsasleep; do cp "$T/p" "$T/$n"; done
cp "$T/closed/com.apple.WebKit.WebContent" "$T/closed/service"
all=''; run() { "$@" & p=$!; all="$all $p"; }
run "$W" "$L/HisnWeb.dylib"; good=$p
run "$W" "$L/HisnWeb.dylib" rwx; rwx=$p
run "$W" "$T/bad/HisnWeb.dylib"; part=$p
run "$W" "$T/two/HisnWeb.dylib"; two=$p
run "$W" "$T/def/HisnWeb.dylib"; def=$p
run "$W" "$T/three/HisnWeb.dylib"; three=$p
run "$W" "$T/unshared/HisnWeb.dylib"; unshared=$p
run "$W" "$J/basebin/systemhook.dylib"; sleepy=$p
run "$W" "$J/basebin/systemhook.dylib" "$L/HisnFix.dylib"; none=$p
run "$T/IMTranscoderAgent" "$L/HisnMedia.dylib"; msg=$p
run "$T/tlsyes" "$L/HisnFix.dylib" "$TLS"; run "$T/tlswait" "$T/wait/HisnFix.dylib"; run "$T/tlsfail" "$T/fail/HisnFix.dylib" "$TLS"; run "$T/tlsoff" "$T/off/HisnFix.dylib" "$TLS"
run "$T/tlsnone" "$TLS"; run "$T/tlsasleep" "$TLS" "$J/basebin/systemhook.dylib"; run "$T/closed/service"   # cannot be inspected
old() { touch -t 202001010000 "$E/policy.conf"; }
r() { js "$T/out" "[p for p in d[\"processes\"] if p[\"pid\"] == $1][0][\"$2\"] == $3"; }   # field of one process
sleep 2; h level 3; old; hj verify
ok "verify: active" 'r $good result "\"active\"" && r $good kind "\"web\"" && r $good problems "[]" && r $good rejected_images 3 && r $good writable_code_regions 0'
ok "verify: writable code" 'r $rwx result "\"rwx\""'
ok "verify: failed parts by name" 'r $part result "\"partial\"" && r $part problems "[\"iokit\", \"xslt\"]"'
ok "verify: list of another owner in a web process" 'r $two result "\"active\""'
ok "verify: policy not readable by the process" 'r $def result "\"partial\"" && r $def problems "[\"policy\"]"'
ok "verify: prepared in advance" 'r $sleepy result "\"not_started\""'
ok "verify: other tweaks loaded, Hisn not" 'r $none result "\"not_loaded\""'
ok "verify: iMessage service" 'r $msg result "\"active\"" && r $msg kind "\"app\""'
ok "verify: counts" '[ $rc = 3 ] && js "$T/out" "d[\"checked\"] == 9 and d[\"problems\"] == 7 and d[\"applied\"] and d[\"fix_unreadable\"] == 1 and not d[\"kill_switch\"]"'
cat >"$T/fix.py" <<'P'
import json, sys
d = json.load(open(sys.argv[1])); f = {x["key"]: x for x in d["fixes"]}; t = f["net.tls_leaf"]; g = f["text.glyphs"]; no = set(d["fix_not_covered"])
n = lambda x: [x[k] for k in ("covered", "waiting", "failed", "old", "refused")]
sys.exit(0 if n(t) == [2, 1, 1, 1, 4] and n(g) == [1, 2, 0, 1, 3] and {k for k, x in f.items() if not x["on"]} == {"web.animation", "web.history"} and "tlsnone" in no and not {"tlsasleep", "tlsyes", "tlsoff"} & no else 1)
P
ok "verify: fixes" 'python3 -I "$T/fix.py" "$T/out"'
echo 3.0.13 >"$J/basebin/.version"
h report; ok "report: complete, and tests/compat/reports.py understands it" '[ $rc = 0 ] && grep -qx "jailbreak Dopamine=3.0.13" "$T/out" && grep -q "^fixes net.tls_leaf=2/1/1 " "$T/out" && [ "$(tail -1 "$T/out")" = end ] && sed "s/^device .*/device iPhone10,1 arm64/; s/^\(ios [^ ]*\) .*/\1 20F66/" "$T/out" | python3 -I "$src/../tests/compat/reports.py" check >"$T/md" && awk "length > 1200 { exit 1 }" "$T/out" && grep -q "failed component: .iokit" "$T/md" && grep -q "net.tls_leaf. could not be installed in its library" "$T/md"'
ok "report: no process names and no paths" '! grep -Eq "tls(yes|none|wait)|IMTranscoder|WebContent|/var|/usr" "$T/out"'
ok "report: what Hisn refused" 'grep -qx "blocked pictures.pages=21 pictures.messages=3 net.tls_leaf=4 text.glyphs=3" "$T/out"'
ok "report: where a part failed" 'grep -qx "trouble pages.iokit pages.policy pages.xslt" "$T/out"'
h verify
ok "verify: text" 'grep -q "did not work: the IOKit block, the XSLT block" "$T/out" && grep -q "allow-list left to iOS" "$T/out" && grep -q "pid $sleepy.*not opened yet" "$T/out" && [ "$(grep -c CVE-2026-114015 "$T/out")" = 1 ]'
touch -t 203001010000 "$E/policy.conf"; hj verify; ok "verify: policy written while the clock was ahead" 'r $good result "\"active\""'
h level 4; old; hj verify; ok "verify: level 4" 'r $three result "\"active\"" && r $unshared problems "[\"shared\"]"'
lib "$T/fonts/HisnWeb.dylib" "HISNWEB1:$(echo "$web2" | sed 's/off=3;extras=8/off=5;extras=8;shared=off;fonts=UNAVAILABLE/')"
run "$W" "$T/fonts/HisnWeb.dylib"; sleep 1; hj verify; ok "verify: level 4, web fonts that could not be blocked" 'r $p result "\"partial\"" && r $p problems "[\"fonts\"]" && grep -q "did not work: the block on web fonts" "$T/out"'; kill $p; wait $p 2>/dev/null
web4="$(echo "$web2" | sed 's/off=3;extras=8/off=5;extras=8;shared=off;fonts=off/')"
lib "$T/nofont/HisnWeb.dylib" "HISNWEB1:$web4"; lib "$T/jit/HisnWeb.dylib" "HISNWEB1:$(echo "$web4" | sed 's/iokit=denied/iokit=UNAVAILABLE/')"
run "$W" "$T/nofont/HisnWeb.dylib"; p=$!; run "$W" "$T/jit/HisnWeb.dylib" rwx; q=$!; sleep 1; h report
ok "report: every web font refused, and writable code beside a failed part" 'grep -q "^trouble .*pages.every-web-font-refused .*pages.iokit .*pages.rwx" "$T/out"'; kill $p $q; wait $p $q 2>/dev/null
rm "$T/ldm"; hj verify; ok "verify: level 4 without the lockdown preference" '[ $rc = 3 ] && r $three result "\"partial\"" && r $three problems "[\"lockdown\"]" && js "$T/out" "not d[\"applied\"]"'
h verify; ok "verify: says what to do" 'grep -q "did not work: Lockdown Mode for web pages" "$T/out" && grep -q "Run as root: hisnctl apply" "$T/out"'
export HISN_OS=15.8.3; hj verify; ok "verify: iOS 15 has neither lockdown nor shared workers" 'r $unshared result "\"active\"" && js "$T/out" "d[\"applied\"]"'; export HISN_OS=16.5; h level 3
rm "$E/policy.conf"; hj verify; ok "verify: no policy file, defaults are right" 'r $def result "\"outdated\"" && js "$T/out" "d[\"policy_active\"]"'
h level 3; hj verify; ok "verify: started before the change" 'r $good result "\"outdated\"" && r $part result "\"outdated\"" && r $part problems "[]"'
h level 1; old; hj verify; ok "verify: other level" 'r $good result "\"outdated\"" && [ $rc = 3 ]'
python3 -I -c 'import plistlib, sys; plistlib.dump({"level": 2, "media_types": False, "net_tls_leaf": False}, open(sys.argv[1], "wb"))' "$S.plist"; h apply; old
hj verify; ok "verify: the service keeps its own list" 'r $msg result "\"active\"" && js "$T/out" "not d[\"fixes\"][0][\"on\"] and d[\"fixes\"][0][\"covered\"] == 0 and d[\"fixes\"][1][\"on\"]"'
h verify; ok "verify: certificate check off" 'grep -q "CVE-2026-114015): off, as set" "$T/out"'
export HISN_OS=18.7.13; h verify; ok "verify: Apple has fixed it here" 'grep -q "lock.usb (CVE-2025-24200): not needed" "$T/out"'; export HISN_OS=16.5
h disable; h verify; ok "verify: kill switch" '[ $rc = 3 ] && grep -q "kill switch is on" "$T/out"'
kill $all 2>/dev/null; wait $all 2>/dev/null; sleep 1
hj verify; ok "verify: kill switch without any process" '[ $rc = 3 ] && js "$T/out" "d[\"kill_switch\"] and d[\"checked\"] == 0"'
rm "$S.plist"; h enable; run "$W" "$J/basebin/systemhook.dylib"; sleep 1; h verify; ok "verify: only a prepared process is no success" '[ $rc = 1 ] && grep -q "open one and try again" "$T/out"'
touch "$J/basebin/.safe_mode"; h verify; ok "verify: safe mode" '[ $rc = 3 ] && grep -q "Safe mode is on" "$T/out"'; rm "$J/basebin/.safe_mode"
end() { kill $all 2>/dev/null; wait $all 2>/dev/null; all=''; }
fixed() { js "$T/out" "[[f[k] for k in (\"covered\", \"old\", \"without\")] for f in d[\"fixes\"] if f[\"key\"] == \"msg.resend\"] == [$1] and d[\"problems\"] == $2 and d[\"reboot_for\"] == $3"; }
end; h level 3; old; cp "$T/p" "$T/imagent"; cp "$T/p" "$T/apsd"; lib "$T/sent/HisnFix.dylib" "HISNFIX1:resend=1,0;us=5"
run "$W" "$L/HisnWeb.dylib"; run "$T/apsd" "$TLS"; sleep 1.1; echo x >"$L/HisnFix.plist"; touch "$L/HisnFix.dylib"; chmod 755 "$L/HisnFix.dylib"
hj verify; ok "verify: a service that needs a userspace reboot is not a success" '[ $rc = 3 ] && fixed "[0, 0, 0]" 0 "[\"apsd\"]"'
end; sleep 0.2; run "$W" "$L/HisnWeb.dylib"; run "$T/imagent" "$T/sent/HisnFix.dylib"; sleep 1; hj verify; ok "verify: everything in place" '[ $rc = 0 ] && fixed "[1, 0, 0]" 0 "[]"'
run "$T/imagent" "$J/basebin/systemhook.dylib"; sleep 1; hj verify; ok "verify: tweaks are kept out of the only process with the bug" '[ $rc = 3 ] && fixed "[1, 0, 1]" 1 "[]"'
h verify; ok "verify: says so" 'grep -q "msg.resend.*active in 1, NOT active in 1 that" "$T/out"'
h report; ok "report: and so does the report" 'grep -qx "fix-not-loaded msg.resend" "$T/out" && ! grep -q "^services-without-fix" "$T/out"'
run "$T/apsd" "$TLS"; sleep 1; h report; ok "report: a network service that started without HisnFix" 'grep -qx "services-without-fix apsd" "$T/out"'
end; h level 3; old; run "$W" "$T/three/HisnWeb.dylib"; sleep 1; h report
ok "report: a process that started after the change has other settings" 'grep -qx "pages outdated=1" "$T/out" && grep -qx "trouble pages.settings-mismatch" "$T/out"'
touch -t 203001010000 "$E/policy.conf"; hj verify; ok "report: no mismatch while the time of the change cannot be trusted" 'js "$T/out" "not any(\"mismatch\" in p for p in d[\"processes\"])"'
sleep 1.1; python3 -I -c 'import os, sys; os.utime(sys.argv[1])' "$E/policy.conf"; h report; ok "report: an old process is no mismatch" 'grep -qx "pages outdated=1" "$T/out" && ! grep -q "settings-mismatch" "$T/out"'
end; run "$T/closed/com.apple.WebKit.WebContent"; p=$!; sleep 1; hj verify; ok "verify: a web page that cannot be inspected is not a success" '[ $rc = 3 ] && r $p result "\"unknown\"" && js "$T/out" "d[\"problems\"] == 1"'
lib "$T/esc/HisnWeb.dylib" "HISNWEB1:$(printf '\033[2J')$web2"   # a process can write anything into its own text
end; run "$W" "$T/esc/HisnWeb.dylib"; p=$!; sleep 1; h verify; ok "verify: no escape byte from another process" 'grep -q "pid $p" "$T/out" && ! grep -q "$(printf "\033")" "$T/out"'
end
}

# Real processes stand for apps; what the kernel says about them comes from a file.
p_restart() {
build; export HISN_OS=16.5; h level 1
python3 -I -c 'import plistlib, sys; plistlib.dump({"Filter": {"Bundles": ["com.test.mail", "com.apple.imtranscoding.IMTranscoderAgent"]}}, open(sys.argv[1], "wb"))' "$L/HisnMedia.plist"
echo x >"$L/HisnFix.plist"
lib() { mkdir -p "$(dirname "$1")"; echo "char s[] __attribute__((used, section(\"__DATA,__data\"))) = \"$2\";" >"$T/l.c"; $CC -dynamiclib "$T/l.c" -o "$1"; }
lib "$L/HisnMedia.dylib" "HISNMED1:policy=file"; lib "$L/HisnWeb.dylib" "HISNWEB1:policy=file"; lib "$T/off/HisnFix.dylib" "HISNFIX1:tls=0,0;us=0"; lib "$L/HisnFix.dylib" "HISNFIX1:tls=1,0;us=5"
TLS="$T/x/usr/lib/libboringssl.dylib"; lib "$TLS" x
echo 'int main(int c, char **v) { for (int i = 1; i < c; i++) if (!strcmp(v[i], "child")) { if (!fork()) { execl("/bin/sleep", "sleep", "15", NULL); _exit(0); } } else if (!dlopen(v[i], 2)) puts(dlerror()); sleep(60); }' >"$T/p.c"
echo '<plist version="1.0"><dict><key>com.apple.security.get-task-allow</key><true/></dict></plist>' >"$T/e.plist"
$CC -w -include dlfcn.h -include stdio.h -include string.h -include unistd.h "$T/p.c" -o "$T/p"; codesign -f -s - --entitlements "$T/e.plist" "$T/p" 2>/dev/null
app() { mkdir -p "$T/$1.app"; cp "$T/p" "$T/$1.app/$1"; python3 -I -c 'import plistlib, sys; plistlib.dump({"CFBundleIdentifier": sys.argv[2], "CFBundleDisplayName": sys.argv[3]}, open(sys.argv[1], "wb"))' "$T/$1.app/Info.plist" "$2" "$3"; }
app Mail com.test.mail "My Mail"; app Browser com.test.browser Browser; app Player com.test.player Player; app Chat com.test.chat Chat; app New com.test.new New; app Paper com.test.paper Wallpaper; app Store com.test.store Store;
python3 -I -c 'import plistlib, sys; f = sys.argv[1]; d = plistlib.load(open(f, "rb")); d["SBAppTags"] = ["hidden"]; plistlib.dump(d, open(f, "wb"))' "$T/Paper.app/Info.plist"
 app Early com.test.early Early
W="$T/com.apple.WebKit.WebContent"; cp "$T/p" "$W"; for n in IMTranscoderAgent service profiled apsd; do cp "$T/p" "$T/$n"; done
all=''; : >"$T/kernel.all"
run() { s=$1; f=$2; shift 2; "$@" & p=$!; all="$all $p"; echo "$p $s $f" >>"$T/kernel.all"; }
run 1 1 "$T/Mail.app/Mail" "$L/HisnMedia.dylib" "$L/HisnFix.dylib"; mail=$p          # paused, own old settings
run 1 2 "$T/Browser.app/Browser" "$L/HisnFix.dylib"; browser=$p; run 25 2 "$W" "$L/HisnWeb.dylib"; page=$p   # paused, only its web process is old
run 64 3 "$T/Player.app/Player" "$L/HisnFix.dylib"; player=$p; run 25 3 "$W" "$L/HisnWeb.dylib"; song=$p      # plays: not paused although its page is
run 25 9 "$W" "$L/HisnWeb.dylib"; alone=$p                       # the owner of this page is unknown
run 1 4 "$T/Chat.app/Chat" "$T/off/HisnFix.dylib" "$TLS"; chat=$p  # started while the certificate check was off
run 1 5 "$T/Early.app/Early" "$TLS"; early=$p                      # started before Hisn was installed
run 24 6 "$T/IMTranscoderAgent" "$L/HisnMedia.dylib"; idle=$p     # a service without work
run 8 7 "$T/service" "$TLS"; service=$p                            # a service of iOS: only a restart of the phone's software helps
run 1 10 "$T/Paper.app/Paper" "$TLS"; paper=$p                     # a system app that the user cannot close
run 1 10 "$W" "$L/HisnWeb.dylib"; inside=$p                       # its web page: no app that anybody could close
run 8 12 "$T/profiled"; run 8 13 "$T/apsd" "$TLS"                 # services that need a patch and started without it
run 1 11 "$T/Store.app/Store" child "$TLS"; store=$p               # paused, but the program that it has started goes on
sleep 1.5; touch "$L/HisnFix.dylib"; chmod 755 "$L/HisnFix.dylib"; python3 -I -c 'import os, sys; os.utime(sys.argv[1])' "$E/policy.conf"; sleep 1.1
run 1 8 "$T/New.app/New" "$L/HisnFix.dylib" "$TLS"; new=$p         # paused, current settings
sleep 1
names() { js "$T/out" "sorted((a[\"name\"], a[\"paused\"]) for a in d[\"old_apps\"]) == $1"; }
alive() { for x in "$@"; do kill -0 $x 2>/dev/null || return 1; done; }
gone() { for x in "$@"; do ! kill -0 $x 2>/dev/null || return 1; done; }
hj verify; ok "restart: without the kernel's answer nothing counts as paused" 'js "$T/out" "len(d[\"old_apps\"]) == 9 and not any(a[\"paused\"] for a in d[\"old_apps\"])"'
h restart; ok "restart: without the kernel's answer nothing is ended" '[ $rc = 0 ] && alive $all && ! grep -q "Closed suspended" "$T/out"'
cp "$T/kernel.all" "$T/kernel"; hj verify; ok "restart: a web page of a system app is not reported to the user" 'js "$T/out" "[(p[\"result\"], p[\"text\"][:7]) for p in d[\"processes\"] if p[\"pid\"] == $inside] == [(\"hidden\", \"running\")]"'
ok "restart: services that only a userspace reboot helps" 'js "$T/out" "d[\"reboot_for\"] == [\"apsd\", \"profiled\"] and [f[\"old\"] for f in d[\"fixes\"] if f[\"key\"] in (\"msg.resend\", \"lock.usb\")] == [0, 1]"'
ok "restart: who is old, and who is paused" 'names "[(\"Browser\", True), (\"Chat\", True), (\"Early\", True), (\"IMTranscoderAgent\", True), (\"My Mail\", True), (\"Player\", False), (\"Store\", False), (\"com.apple.WebKit.WebContent\", False)]"'
ok "restart: an app and its pages belong together" 'js "$T/out" "[a[\"pids\"] for a in d[\"old_apps\"] if a[\"bundle\"] == \"com.test.browser\"] == [[$browser, $page]]"'
sed "s/^$mail 1 /$mail 64 /; s/^$idle 24 /$idle 56 /" "$T/kernel.all" >"$T/opened"; h restart   # opened after the first look; the service got work
ok "restart: paused apps end, all others stay" '[ $rc = 0 ] && gone $browser $page $chat $early && alive $mail $idle $player $song $alone $service $new $paper $store'
ok "restart: says what it did" 'grep -q "old settings: Browser, Chat, Early$" "$T/out" && grep "not closed" "$T/out" | grep "My Mail" | grep -q Player'
cp "$T/kernel.all" "$T/kernel"; Q="$S.request.plist"; V="$S.result-restart.json"; A=6F0C0000-0000-4000-8000-000000000001
python3 -I -c 'import plistlib, sys; plistlib.dump({"id": sys.argv[2], "run": "restart"}, open(sys.argv[1], "wb"))' "$Q" $A; h respond
ok "restart: asked by Settings" '[ $rc = 0 ] && gone $mail $idle && alive $player $song $alone $service $new $paper $store && js "$V" "d[\"id\"] == \"$A\" and d[\"state\"] == \"done\" and d[\"restart\"][\"ended\"] == [\"My Mail\", \"IMTranscoderAgent\"] and [a[\"name\"] for a in d[\"verify\"][\"old_apps\"]] == [\"Player\", \"com.apple.WebKit.WebContent\", \"Store\"]"'
kill $all 2>/dev/null; wait $all 2>/dev/null
# A tweak manager keeps Hisn out of one app but loads another tweak there: no new start changes that.
all=''; : >"$T/kernel.all"; lib "$L/Other.dylib" x
run 1 1 "$T/Mail.app/Mail" "$L/Other.dylib"; mail=$p; run 1 2 "$T/Chat.app/Chat" "$L/HisnFix.dylib" "$TLS"; chat=$p; run 8 3 "$T/service" "$L/HisnFix.dylib"; sleep 1; cp "$T/kernel.all" "$T/kernel"
hj restart; ok "restart: an app without tweaks is not ended for nothing" '[ $rc = 0 ] && alive $mail $chat && js "$T/out" "d[\"ended\"] == d[\"in_use\"] == []"'
hj verify; ok "restart: it is named as not loaded" 'js "$T/out" "[p[\"result\"] for p in d[\"processes\"]] == [\"not_loaded\"] and d[\"reboot_for\"] == []"'
# A patch is turned off: apps that have it use old settings.
python3 -I -c 'import plistlib, sys; plistlib.dump({"level": 1, "net_tls_leaf": False}, open(sys.argv[1], "wb"))' "$S.plist"; h apply; hj verify
ok "restart: a patch that was turned off" 'names "[(\"Chat\", True)]" && js "$T/out" "d[\"fixes\"][0][\"old\"] == 2 and d[\"fixes\"][0][\"covered\"] == 0 and d[\"reboot_for\"] == [\"service\"]"'
mv "$T/Chat.app/Info.plist" "$T/i"; hj verify; ok "restart: an app that cannot be identified is left alone" 'names "[(\"Chat\", False)]"'; mv "$T/i" "$T/Chat.app/Info.plist"
kill $all 2>/dev/null; wait $all 2>/dev/null
# A long list is shown to the end: each name is cleaned and cut on its own, never the joined list.
all=''; : >"$T/kernel.all"; n=AServiceWithAVeryLongNameThatFillsTheLine   # the old cut at 200 characters fell in the fifth of them
for i in 1 2 3 4 5 6; do cp "$T/p" "$T/s$i-$n"; cp "$T/p" "$T/0u$i-$n"; run 8 1 "$T/s$i-$n" "$L/HisnFix.dylib"; run 8 2 "$T/0u$i-$n" "$TLS"; done
e="$(printf 'z\033[31m')"; cp "$T/p" "$T/$e"; run 8 3 "$T/$e" "$L/HisnFix.dylib"; sleep 1; h verify
list() { for i in 1 2 3 4 5 $2; do printf '%s, ' "$1$i-$n"; done; }
ok "verify: every service that needs a userspace reboot is named" 'grep -qF "old settings: $(list s 6)z [31m" "$T/out" && ! grep -q "$(printf "\033")" "$T/out"'
ok "verify: the processes without patches that are shown are shown whole" 'l="$(list 0u)"; grep -qF ": ${l%, } ... (all: --json)." "$T/out"'
kill $all 2>/dev/null; wait $all 2>/dev/null
# iOS holds a small service although it could end: something still needs it
all=''; : >"$T/kernel.all"; run 80 1 "$T/IMTranscoderAgent" "$L/HisnMedia.dylib"; held=$p; run 24 2 "$T/IMTranscoderAgent" "$L/HisnMedia.dylib"; idle=$p; sleep 1.1; python3 -I -c 'import os, sys; os.utime(sys.argv[1])' "$E/policy.conf"
cp "$T/kernel.all" "$T/kernel"; h restart; ok "restart: a service that is held stays" '[ $rc = 0 ] && gone $idle && alive $held'; kill $all 2>/dev/null; wait $all 2>/dev/null
hj restart; ok "restart: nothing open" '[ $rc = 0 ] && js "$T/out" "d[\"ended\"] == d[\"in_use\"] == []"'
}

traces() { mkdir -p "$J/usr/share/hisn"; echo "{\"paths\": [\"$T/trace-<uuid>\"], \"processes\": [\"bh\"], \"sha256\": [{\"hash\": \"$(printf evil | shasum -a 256 | cut -c1-64)\", \"name\": \"sample\"}], \"domains\": [\"x.example\"]}" >"$1"; }

p_scan() {
build
ioc="$(sed -n 's/^#define H_IOC *@"\(.*\)".*/\1/p' "$T/tool/HUtil.h")"; mkdir -p "$(dirname "$ioc")"
h scan; ok "scan: no list" '[ $rc = 1 ]'
for t in '{}' '{"paths": ["/x"]}' '{"paths": ["/x"], "sha256": []}' '{"paths": [], "sha256": ["00"]}' '{"paths": ['; do echo "$t" >"$ioc"; h scan; ok "scan: an empty list is an error: $t" '[ $rc = 1 ] && grep -q "cannot load the trace list" "$T/out" && ! grep -q "No known traces" "$T/out"'; done; traces "$ioc"
hj scan; ok "scan: nothing there" '[ $rc = 0 ] && js "$T/out" "d[\"clean\"] and d[\"checks\"] == {\"paths\": 1, \"hashes\": 1, \"process_names\": 1} and d[\"device\"][\"shutdown_log\"] == {\"checked\": False, \"entries\": 0, \"developer\": 0, \"suspicious\": []} and \"root_certificates\" not in d[\"device\"] and \"lock_screen\" not in d[\"device\"] and {\"shutdown_log_unreadable\", \"markers_not_searched\"} <= {n[\"code\"] for n in d[\"note_items\"]} and len(d[\"notes\"]) == len(d[\"note_items\"])"'
python3 -I - "$T" <<'P'
import plistlib, sqlite3, sys
T = sys.argv[1] + '/dev/'
def w(n, d): plistlib.dump(d, open(T + n, 'wb'), fmt=plistlib.FMT_BINARY)
w('profile-1.stub', {'PayloadDisplayName': 'Work\n\x1b[31m phone', 'PayloadContent': [{'PayloadType': 'com.apple.security.root'}, {'PayloadType': 'com.apple.mdm'}]})
w('profile-2.stub', {'PayloadIdentifier': 'org.root', 'PayloadContent': [{'PayloadType': 'com.apple.security.root'}]})
w('profile-3.stub', {'PayloadDisplayName': 'x' * 5000, 'PayloadContent': 'odd', 'OTAProfileStub': 7})
w('profile-4.stub', {'PayloadDisplayName': 5, 'OTAProfileStub': {'PayloadContent': [3, {'PayloadType': 'com.apple.mdm'}]}})
open(T + 'profile-5.stub', 'w').write('junk'); w('PayloadManifest.plist', {})
w('EffectiveUserSettings.plist', {'restrictedBool': {'allowAssistantWhileLocked': {'value': True}, 'allowLockScreenControlCenter': {'value': False}, 'allowLockScreenTodayView': 3}})
db = sqlite3.connect(T + 'TrustStore.sqlite3'); db.execute('CREATE TABLE tsettings (sha256 BLOB)'); db.executemany('INSERT INTO tsettings VALUES (?)', [(b'a',), (b'b',)]); db.commit()
line = '\t\tremaining client pid: %d (%s)\n'
open(T + 'shutdown.log', 'wb').write(b'\0' * (5 << 20) + b'After 1.2s, these clients are still here:\n' + ''.join([line % (7, '/usr/libexec/secret-name'), line % (8, '/private/var/containers/Bundle/Application/U/Bank.app/Bank'),
    line % (9, '/private/var/db/com.apple.xpc.roleaccountd.staging/bh'), line % (9, '/var/db/com.apple.xpc.roleaccountd.staging/bh'), line % (10, '/private/var/tmp/a (b)'), line % (11, '/private/var/db/com.apple.xpc.roleaccountd.staging/exec/com.apple.dt.x.xpc.1.xpc/x')]).encode() + b'\t\tremaining client pid: 1 )(\n\t\tremaining client pid: \xff\xfe\n')
P
sum="$(cat "$T"/dev/* | shasum)"; hj scan
ok "scan: profiles" 'js "$T/out" "[p[\"kind\"] for p in d[\"device\"][\"profiles\"]] == [\"mdm\", \"root_certificate\", \"profile\", \"mdm\", \"profile\"] and d[\"device\"][\"profiles\"][0][\"name\"] == \"Work  [31m phone\" and len(d[\"device\"][\"profiles\"][2][\"name\"]) == 200 and d[\"device\"][\"profiles\"][4][\"name\"] == \"profile-5.stub\""'
ok "scan: added root certificates" 'js "$T/out" "d[\"device\"][\"root_certificates\"] == 2"'
ok "scan: shutdown log" '[ $rc = 3 ] && js "$T/out" "d[\"clean\"] and d[\"device\"][\"shutdown_log\"] == {\"checked\": True, \"entries\": 8, \"developer\": 1, \"suspicious\": [\"/private/var/db/com.apple.xpc.roleaccountd.staging/bh\", \"/private/var/tmp/a (b)\"]}" && ! grep -Eq "Bank|secret-name" "$T/out"'
ok "scan: lock screen" 'js "$T/out" "d[\"device\"][\"lock_screen\"] == {\"siri\": True, \"control_center\": False}"'
h scan; ok "scan: text" 'grep -q "entries: 8, suspicious: 2" "$T/out" && grep -q "1 from Apple" "$T/out" && grep -q "Usable while locked: Siri\." "$T/out" && ! grep -qi infected "$T/out"'
ok "scan changes nothing" '[ "$(cat "$T"/dev/* | shasum)" = "$sum" ]'
mv "$T/dev/shutdown.log" "$T/real.log"; ln -s "$T/real.log" "$T/dev/shutdown.log"; echo x >"$T/dev/TrustStore.sqlite3-wal"
hj scan; ok "scan: linked log, unfinished store" '[ $rc = 0 ] && js "$T/out" "not d[\"device\"][\"shutdown_log\"][\"checked\"] and \"root_certificates\" not in d[\"device\"]"'
mkdir -p "$T/tmp/1/2/3/4/5/6/7"; printf evil >"$T/caches/a"; hj scan; ok "scan: a deep folder does not end the search in the other ones" '[ $rc = 3 ] && js "$T/out" "d[\"files\"] == {\"files_hashed\": 1, \"files_skipped\": 0, \"limit_reached\": True}"'; rm "$T/caches/a"
printf evil >"$T/tmp/a"; touch "$T/trace-1"; hj scan; ok "scan: published traces" '[ $rc = 3 ] && js "$T/out" "sorted(f[\"kind\"] for f in d[\"findings\"]) == [\"file_hash\", \"path\"] and not d[\"clean\"]"'; rm "$T/tmp/a" "$T/trace-1"
mkfile -n 33m "$T/tmp/large"; hj scan; ok "scan: a file that is too large is counted as skipped" '[ $rc = 0 ] && js "$T/out" "d[\"files\"][\"files_skipped\"] == 1"'; rm "$T/tmp/large"
# running programs: $T/sys stands for the system folders and $T/run for the data folders
echo 'int main(int c, char **v) { if (c > 1 && !dlopen(v[1], 2)) puts(dlerror()); sleep(30); }' >"$T/p.c"; echo 'int x;' >"$T/l.c"
echo '<plist version="1.0"><dict><key>com.apple.security.get-task-allow</key><true/></dict></plist>' >"$T/e.plist"
$CC -w -include dlfcn.h -include stdio.h -include unistd.h "$T/p.c" -o "$T/p"; codesign -f -s - --entitlements "$T/e.plist" "$T/p" 2>/dev/null
for f in "$L/tweak.dylib" "$T/foreign.dylib"; do $CC -dynamiclib "$T/l.c" -o "$f"; done; mkdir -p "$J/usr/bin"; for n in sys/locationd run/tool bh sys/bh jb/usr/bin/bh; do cp "$T/p" "$T/$n"; done
found() { hj scan; js "$T/out" "sorted((f[\"kind\"], f[\"subject\"].replace(\"$T/\", \"\").split(\" (\")[0]) for f in d[\"findings\"]) == [$1]"; }
all=''; for n in sys/bh jb/usr/bin/bh; do "$T/$n" & all="$all $!"; done; "$T/sys/locationd" "$L/tweak.dylib" & all="$all $!"; sleep 1
ok "scan: programs of iOS and of the jailbreak, and a tweak" 'found "" && [ $rc = 0 ] && js "$T/out" "d[\"images_checked\"][\"locationd\"] > 1"'
rm "$L/tweak.dylib"; ok "scan: a tweak that was removed while it is loaded" 'found "" && [ $rc = 0 ]'
"$T/bh" & all="$all $!"; "$T/run/tool" & all="$all $!"; "$T/sys/locationd" "$T/foreign.dylib" & all="$all $!"; sleep 1
ok "scan: a known name, a program in a data folder, and foreign code in a service" 'found "(\"loaded_image\", \"foreign.dylib in locationd\"), (\"process_name\", \"bh\"), (\"process_path\", \"run/tool\")" && [ $rc = 3 ]'
kill $all; wait $all 2>/dev/null
}

p_respond() {
build; compile "$T/h2" -DH_MOBILE=12345 & other=$!
ioc="$(sed -n 's/^#define H_IOC *@"\(.*\)".*/\1/p' "$T/tool/HUtil.h")"; mkdir -p "$(dirname "$ioc")" "$T/versions"; traces "$ioc"; h level 1
Q="$S.request.plist"; V="$S.result-verify.json"; Y="$S.result-safety.json"
A=6F0C0000-0000-4000-8000-000000000001; B=6F0C0000-0000-4000-8000-000000000002; C=6F0C0000-0000-4000-8000-000000000003
req() { python3 -I -c 'import plistlib, sys; plistlib.dump(eval(sys.argv[2]), open(sys.argv[1], "wb"))' "$Q" "$1"; }
quiet() { [ $rc = "$1" ] && [ ! -e "$V" ] && [ ! -e "$Y" ]; }
h respond; ok "respond: no request" 'quiet 0'
for q in '{"id": "x", "run": "verify"}' "{'id': '$A', 'run': 'disable'}" "{'id': '$A', 'run': '../../x'}" "{'id': 5, 'run': 'verify'}" "{'id': '$A', 'run': ['verify']}" "{'id': '$A'}" '[1, 2]' "{'id': '$A', 'run': 'verify', 'pad': 'x' * 5000}" "{'id': '${A}0', 'run': 'verify'}"; do
  req "$q"; h respond; ok "respond: junk request $q" 'quiet 0'
done
echo junk >"$Q"; h respond; ok "respond: not a property list" 'quiet 0'
rm "$Q"; mkfifo "$Q"; h respond; ok "respond: a pipe" 'quiet 0'; rm "$Q"
req "{'id': '$A', 'run': 'verify'}"; mv "$Q" "$T/q"; ln -s "$T/q" "$Q"; h respond; ok "respond: a link" 'quiet 0'; rm "$Q"; mv "$T/q" "$Q"
touch -t 202001010000 "$Q"; h respond; ok "respond: too old" 'quiet 0'; touch -t 203001010000 "$Q"; h respond; ok "respond: from the future" 'quiet 0'; touch "$Q"
wait $other; rc=0; "$T/h2" respond >/dev/null 2>&1 || rc=$?; ok "respond: wrong owner" 'quiet 0'
touch "$T/versions/on"; h respond; rm "$T/versions/on"
ok "respond: verify" '[ $rc = 0 ] && js "$V" "d[\"schema\"] == 1 and d[\"id\"] == \"$A\" and d[\"run\"] == \"verify\" and d[\"state\"] == \"done\" and d[\"error\"] == \"\" and d[\"finished\"] >= d[\"started\"] > d[\"boot\"] > 0 and d[\"policy_mtime\"] > 0 and \"processes\" in d[\"verify\"] and \"fixes\" in d[\"verify\"]" && [ "$(mode "$V")" = 600 ]'
first="$(ls "$T/versions" | head -1)"; ok "respond: running comes first" '[ "$(ls "$T/versions" | wc -l)" -eq 2 ] && js "$T/versions/$first" "d[\"state\"] == \"running\" and d[\"finished\"] == 0 and \"verify\" not in d and d[\"id\"] == \"$A\""'
i=$(stat -f %i "$V"); h respond; ok "respond: one answer for one request" '[ $rc = 0 ] && [ "$(stat -f %i "$V")" = "$i" ]'
ok "respond: no leftovers" '[ -z "$(find "$E" "$T/m/Library/Preferences" -name "*.??????" -o -name ".send*" | grep -v "\.plist$")" ]'
req "{'id': '$B', 'run': 'safety', 'path': '/etc'}"; h respond
ok "respond: safety" '[ $rc = 0 ] && js "$Y" "d[\"id\"] == \"$B\" and d[\"state\"] == \"done\" and d[\"scan\"][\"clean\"] and \"device\" in d[\"scan\"] and \"summary\" in d[\"harden\"] and \"verify\" not in d" && [ "$(mode "$Y")" = 600 ]'
f="$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["finished"])' "$Y")"; sleep 1
req "{'id': '$C', 'run': 'safety'}"; h respond; ok "respond: safety again within 30 s" '[ $rc = 0 ] && js "$Y" "d[\"id\"] == \"$C\" and d[\"finished\"] == $f"'
python3 -I -c 'import json, sys; d = json.load(open(sys.argv[1])); d["finished"] -= 31; json.dump(d, open(sys.argv[1], "w"))' "$Y"
req "{'id': '$A', 'run': 'safety'}"; h respond; ok "respond: safety later" 'js "$Y" "d[\"id\"] == \"$A\" and d[\"finished\"] >= $f"'
mv "$ioc" "$ioc.x"; echo '{"state": "done", "finished": "junk", "id": 5}' >"$Y"; req "{'id': '$B', 'run': 'safety'}"; h respond
ok "respond: failure is reported" '[ $rc = 1 ] && js "$Y" "d[\"state\"] == \"failed\" and d[\"error\"] == \"trace_list_unreadable\" and \"scan\" not in d and d[\"finished\"] > 0"'; mv "$ioc.x" "$ioc"
rm "$V"; echo keep >"$T/victim"; ln -s "$T/victim" "$V"; req "{'id': '$C', 'run': 'verify'}"; h respond
ok "respond: a planted link is replaced, not followed" '[ "$(cat "$T/victim")" = keep ] && [ ! -L "$V" ] && js "$V" "d[\"id\"] == \"$C\""'
# repeated requests are limited to one check per second, and the first answer does not wait for that
rm "$V"; req "{'id': '$A', 'run': 'verify'}"; "$T/h" respond >/dev/null 2>&1 & w=$!
done_() { i=0; while ! js "$V" "d[\"id\"] == \"$1\" and d[\"state\"] == \"done\"" 2>/dev/null; do sleep 0.05; i=$((i + 1)); [ $i -lt 100 ] || break; done; }
done_ $A; ok "respond: the answer comes before the pause" 'kill -0 $w'; a=$(python3 -I -c 'import os, sys; print(os.stat(sys.argv[1]).st_mtime)' "$V")
req "{'id': '$B', 'run': 'verify'}"; done_ $B; ok "respond: a second between two checks" 'python3 -I -c "import os, sys; sys.exit(os.stat(sys.argv[1]).st_mtime - float(sys.argv[2]) < 0.95)" "$V" $a'; wait $w
# enable
h disable; sleep 1; req "{'id': '$A', 'run': 'enable'}"; h respond; ok "respond: enable" '[ $rc = 0 ] && [ ! -e "$E/disabled" ]'
sleep 1; h disable; h respond; ok "respond: an old request does not undo a later shut-off" '[ $rc = 0 ] && [ -e "$E/disabled" ]'
# a second request while the first one is still being answered, and a second `respond` at that time
rm "$V" "$Y"; python3 -I -c 'import fcntl, os, sys, time; f = os.open(sys.argv[1], os.O_RDWR | os.O_CREAT, 0o600); fcntl.flock(f, fcntl.LOCK_EX); time.sleep(3)' "$E/.lock-respond" & sleep 1
req "{'id': '$B', 'run': 'verify'}"; h respond; ok "respond: only one at a time" 'quiet 0'; wait $!; h respond; ok "respond: after that" 'js "$V" "d[\"id\"] == \"$B\""'
}

p_package() {
# The package scripts with stand-ins for launchctl and hisnctl
J="$T/jb"; E="$J/etc/hisn"; P="$T/m/Library/Preferences/com.yousef.hisn"; mkdir -p "$J/usr/bin" "$J/Library/LaunchDaemons" "$T/m/Library/Preferences" "$T/bin"
for f in postinst prerm postrm; do sed "s#/var/jb#$J#g; s#/var/mobile/#$T/m/#g" "$src/../layout/DEBIAN/$f" >"$T/$f"; done
for n in apply guard respond; do cp "$src/com.yousef.hisn.$n.plist" "$J/Library/LaunchDaemons/" || bad=1; ok "job $n" 'plutil -lint "$src/com.yousef.hisn.$n.plist" >/dev/null'; done
# what starts each job; nothing may keep running or run by the clock
job() { python3 -I -c 'import plistlib, sys
n, watch = sys.argv[2:]; d = plistlib.load(open(sys.argv[1], "rb"))
sys.exit(d["Label"] != "com.yousef.hisn." + n or d["WatchPaths"] != ["/var/mobile/Library/" + watch] or d["ProgramArguments"] != ["/var/jb/usr/bin/hisnctl", n] or bool(d.get("RunAtLoad")) != (n != "respond") or not set(d) <= {"Label", "WatchPaths", "ProgramArguments", "RunAtLoad", "ThrottleInterval", "ProcessType"})' "$src/com.yousef.hisn.$1.plist" "$1" "$2" 2>/dev/null; }
ok "the Settings page has the version of control" '[ "$(plutil -extract CFBundleShortVersionString raw "$src/../prefs/Resources/Info.plist")" = "$version" ]'
ok "the job apply starts with the settings" 'job apply Preferences/com.yousef.hisn.plist'; ok "the job respond starts with a request" 'job respond Preferences/com.yousef.hisn.request.plist'; ok "the job guard starts with a crash report" 'job guard Logs/CrashReporter'
ok "the guard also looks at crashes from before it was loaded" '[ "$(plutil -extract RunAtLoad raw "$src/com.yousef.hisn.guard.plist")" = true ]'
printf '#!/bin/sh\nexit 0\n' >"$T/bin/chown"
# bootstrap fails until the old job is gone; "print" answers for the old job too
cat >"$J/usr/bin/launchctl" <<X
#!/bin/sh
echo "\$*" >>"$T/calls"
case \$1 in
  print) [ -e "$T/dead" ] && exit 1; exit 0 ;;
  bootstrap) [ -e "$T/dead" ] && exit 5; n=\$(grep -c "^bootstrap.*\$(basename "\$3")" "$T/calls"); [ \$n -ge 2 ] || exit 5; exit 0 ;;
esac
exit 0
X
printf '#!/bin/sh\necho "hisnctl $*" >>"%s/calls"\n[ "$1" = version ] && echo "hisnctl 1.0.0"\n[ -e "%s/fail" ] && exit 1\nexit 0\n' "$T" "$T" >"$J/usr/bin/hisnctl"; chmod +x "$T/bin/chown" "$J"/usr/bin/*
s() { rc=0; PATH="$T/bin:$PATH" sh "$T/$1" $2 >"$T/out" 2>&1 || rc=$?; }
mkdir -p "$E"; echo "automatic: x" >"$E/disabled"; echo old >"$E/symbols.conf"
s postinst configure; ok "postinst waits for the new jobs" '[ $rc = 0 ] && [ "$(grep -c "^bootstrap" "$T/calls")" = 6 ] && ! grep -q "did not start" "$T/out" && [ ! -e "$E/disabled" ] && [ ! -e "$E/symbols.conf" ]'
echo "automatic: x" >"$E/disabled"; s postinst "configure 1.0.0-1"; ok "postinst keeps the crash guard's shut-off for the same code" '[ $rc = 0 ] && [ -e "$E/disabled" ]'
s postinst "configure 1.0.0"; ok "postinst keeps it on a reinstall" '[ -e "$E/disabled" ]'
s postinst "configure 0.9.0-2"; ok "postinst clears it for another version" '[ ! -e "$E/disabled" ]'
echo mine >"$E/disabled"; s postinst "configure 0.9.0"; ok "postinst keeps the user's shut-off" '[ -e "$E/disabled" ]'
touch "$T/dead"; sed -i '' 's/sleep 1/:/' "$T/postinst"; s postinst configure
ok "postinst reports a dead job" '[ $rc = 0 ] && [ "$(grep -c "did not start" "$T/out")" = 3 ] && [ -e "$E/disabled" ]'; rm "$T/dead"
: >"$T/calls"; s prerm upgrade; ok "prerm: nothing on upgrade" '[ ! -s "$T/calls" ]'
s prerm remove; ok "prerm stops all jobs" '[ "$(grep -c "^bootout" "$T/calls")" = 3 ] && grep -q "hisnctl cleanup" "$T/calls"'
fill() { mkdir -p "$E"; touch "$E/policy.conf" "$E/perms-backup.plist" "$E/state.plist" "$E/.lock" "$P.plist" "$P.request.plist" "$P.result-verify.json" "$P.result-safety.json" "$P.result-restart.json" "$T/m/Library/Preferences/other.plist"; }
fill; s postrm upgrade; ok "postrm: nothing on upgrade" '[ -e "$E/policy.conf" ] && [ -e "$P.request.plist" ]'
s postrm remove; ok "postrm remove" '[ ! -e "$E/policy.conf" ] && [ -e "$E/perms-backup.plist" ] && [ -e "$P.plist" ] && [ ! -e "$P.request.plist" ] && [ -z "$(ls "$P".result-* 2>/dev/null)" ]'
s postrm purge; ok "postrm purge keeps an unfinished clean-up" '[ -e "$E/state.plist" ] && [ ! -e "$E/perms-backup.plist" ] && [ ! -e "$P.plist" ]'
fill; rm "$E/state.plist"; s postrm purge; ok "postrm purge" '[ ! -e "$E" ] && [ -e "$T/m/Library/Preferences/other.plist" ]'
}

p_guard() {
build; K="$T/m/Library/Logs/CrashReporter"; mkdir -p "$K"; libs; h level 1
for i in 1 2 3; do printf '{}\n{"procPath": "/usr/libexec/x", "faultingThread": 0, "threads": [{"frames": [{"imageIndex": 0}, {"imageIndex": 1}]}], "usedImages": [{"name": "HisnFix.dylib", "path": "%s"}, {"name": "dyld"}]}' "$L/HisnFix.dylib" >"$K/x-$i.ips"; done
touch -t 202001010000 "$K/x-1.ips"; h guard; ok "guard: two crashes today" '[ $rc = 0 ] && [ ! -e "$E/disabled" ]'
touch "$K/x-1.ips"; touch -t 203001010000 "$E/policy.conf"; h guard; ok "guard: works when policy.conf has a time to come" '[ $rc = 0 ] && grep -q "^automatic: 3" "$E/disabled"'
}

parts="${*:-logic harden policy audit verify scan respond restart guard package}"
O="$(cd "$(mktemp -d)" && pwd -P)"; trap 'chmod -R u+w "$O"; rm -rf "$O"' EXIT
for n in $parts; do
  ( T="$O/$n"; mkdir "$T"; bad=1; set -- ; type "p_$n" >/dev/null || { echo "there is no part \"$n\""; exit 1; }; ( bad=0; "p_$n"; exit $bad ) && bad=0; echo $bad >"$O/$n.rc" ) >"$O/$n.out" 2>&1 &
done
wait
rc=0
for n in $parts; do
  grep -v "line [0-9]*: *[0-9]* \(Terminated\|Killed\)\|^$" "$O/$n.out"   # programs that the test itself ended
  if [ "$(cat "$O/$n.rc" 2>/dev/null)" = 0 ]; then echo "$n: passed"; else echo "$n: FAILED"; rc=1; fi
done
exit $rc
