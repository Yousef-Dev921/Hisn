"""Short keys that explain a CVE: what is affected (part_of), what goes wrong (bug_of), how it is reached (via_of) and
what else an attacker gains (impact_more). The texts for the keys are in prefs/Resources/*.lproj/CVE.strings.

Input is only the text of Apple's advisories and ../parts.json. Ordered lists, first match wins. Nothing is read at import.
"""
import re


def _rules(rules):
    return [(k, re.compile(r, re.I)) for k, r in rules]


def _first(rules, text, default):
    for k, r in rules:
        if r.search(text):
            return k
    return default


# ---------------------------------------------------------------- part: component, or the feature of WebKit
WEB_PARTS = {"WEB_WEBGL_OFF": "web_webgl", "WEB_WEBAUDIO_OFF": "web_audio", "WEB_WEBRTC_OFF": "web_rtc", "WEB_XSLT_OFF": "web_xslt"}


def part_of(cid, comp, surface, protections, parts):
    """`parts` is ../parts.json. A new CVE or component that it does not know gets a general part."""
    key = parts["cves"].get(cid) or parts["components"].get(comp)
    if key:
        return key
    if surface == "web":
        return next((WEB_PARTS[m] for m in protections if m in WEB_PARTS), "web_safari" if comp == "Safari" else "webkit")
    return "system"


# ---------------------------------------------------------------- bug: Apple's "Description"
BUG_RULES = _rules([
    # 1. Memory bugs that Apple names. They win over every general word in the same sentence.
    ("double_free", r"double[- ]free"),
    ("uaf", r"use[- ]after[- ]free|dangling pointer"),
    ("type", r"type confusion"),
    ("race", r"race condition|time[- ]of[- ]check"),
    ("uninit", r"uninitiali[sz]ed|memory initiali[sz]ation"),
    ("null", r"null[- ]pointer"),
    ("oob_write", r"out[- ]of[- ]bounds? write"),
    ("oob_read", r"out[- ]of[- ]bounds? read|over-?read"),
    ("oob", r"out[- ]of[- ]bounds?|off[- ]by[- ]one"),
    ("integer", r"integer (over|under)flow|integer truncation"),
    ("overflow", r"(buffer|heap|stack) (over|under)flow|buffer overrun"),
    ("dos", r"memory consumption|memory exhaustion"),
    ("oob", r"memory corruption.*bounds check"),
    ("memory", r"memory (corruption|integrity|safety)"),
    # 2. Other kinds that Apple names, "A ... issue was addressed with ...".
    ("path", r"symlink|symbolic link|hard link|path (handling|traversal)|directory path|file access issue"),
    ("verify", r"certificate (validation|parsing|trust)|signature validation|code[- ]sign|quarantine|gatekeeper|downgrade"),
    ("origin", r"cross-(origin|site)|same[- ]origin|security origin|content security policy|cookie management|script imports|"
               r"iframe sandbox"),
    ("ui", r"user interface issue|spoofing issue|clickjacking|window management"),
    ("lock", r"lock screen|on a locked device|requiring device unlock"),
    ("dos", r"denial[- ]of[- ]service|resource exhaustion|reachable assertion|infinite loop"),
    ("permission", r"(permissions?|authorization|access|entitlements?|sandbox|configuration) issue|issue with app access|"
                   r"access issue existed"),
    ("auth", r"authentication issue|anti-spoofing"),
    ("crypto", r"cryptographic|s/mime|using https|beacon protection|side[- ]channel|encryption issue"),
    ("privacy", r"privacy issue|information (disclosure|leakage)|logging issue"),
    ("logic", r"(logic|correctness) (issue|error)"),
    ("input", r"(validation|injection|parsing|format string|url scheme handling) issues?\b|parsing of urls|environment"),
    # 3. No kind is named, but the correction says what was missing.
    ("oob", r"bounds check"),
    ("memory", r"memory (handling|management)"),
    ("privacy", r"redaction|sanitizing logging|sqlite logging|private data|data protection|data deletion|"
                r"origin information|noise injection|routing of|file metadata"),
    ("permission", r"entitlement|permissions? (check|logic)|access restriction|access control|sandbox restriction|user consent|"
                   r"unauthorized actions|caller's access|container access|restrictions? on the observability|"
                   r"data access restriction"),
    ("auth", r"improved authentication"),
    ("path", r"file paths|file handling|temporary files|path (validation|sanitization)|restricting folders"),
    ("cache", r"handling of caches"),
    ("ui", r"improved ui\b"),
    ("input", r"input (validation|saniti[sz]ation)|url validation"),
    # "improved state management" alone is not here: it names the fix, and Apple uses it for memory bugs too.
    ("logic", r"group membership|handling of url protocols"),
])


NAMED = re.compile(r"^an? (type confusion|logic|input validation) issue|^a buffer overflow|out of bounds write", re.I)


ABOUT_SITES = re.compile(r"iframe|\borigins?\b|cross.?site", re.I)


def bug_of(desc, impact="", web=False):
    """Apple's "Description" sentence -> key. "unknown" when Apple does not say what kind of bug it is, also not in "Impact"."""
    key = _first(BUG_RULES, desc or "", "unknown")
    if key == "unknown" and NAMED.search(impact or ""):
        key = _first(BUG_RULES, impact, key)
    # A permission bug of a website is about other websites only where Apple's sentence says so.
    return "origin" if web and key == "permission" and ABOUT_SITES.search(impact or "") else key


# ---------------------------------------------------------------- via: Apple's "Impact", component, surface
ATTACKER_RULES = _rules([   # the sentence names the attacker, so the rest of the sentence does not matter
    ("chain", r"already achieved|(read and write|memory write) capability|with root privileges"),
    ("backup", r"^restoring|from an ios backup"),
    ("web", r"web ?content sandbox"),
    ("shortcut", r"^an? (malicious )?shortcut\b"),
    ("app", r"^an? (maliciously crafted |malicious |sandboxed |local |unprivileged )*(app|application|process)\b(?! firewall)|"
            r"by a malicious app\b|leaked to the extensions"),
])
VIA_RULES = _rules([
    # Someone who holds the device.
    ("physical", r"physical (access|attack)|face id|lock screen|locked (device|notes|tabs)|usb-c connection|passcode prompt|"
                 r"fail to lock|stolen device protection|use siri|assistive access|private browsing tabs may be accessed|"
                 r"^(?!.*(network|remote)).*(without|after failing) authentication"),
    ("accessory", r"(hid|usb|bluetooth( input)?) device (may|to)|malicious accessory|paired bluetooth device"),
    ("nearby", r"physical proximity|wireless proximity|(radio|bluetooth) range|(bluetooth|wi-?fi) packet|malicious wi-?fi network|"
               r"spoofing a keyboard|wi-?fi mac address|disconnect from a secure network"),
    ("message", r"(?<!hide my )(?<!account )\be-?mails?\b|mail (message|content|preview)|crafted (message|attachment)|"
                r"calendar invitation|imessage group|messages group|remote content may be loaded|caller id\b(?! app)|"
                r"facetime|muting a call|shared via an icloud link"),
    ("web", r"web ?content(?! restrictions)|web ?page|websites?\b|iframe|web extension|javascript|web inspector|same origin|"
            r"content security policy|one origin|html document|download's origin|download malicious content"),
    ("network", r"network (position|traffic|packet)|local network|same network|nfs server|ntlm|proxy server|dns queries|"
                r"server on another origin|incorrect connection|users through their ip address"),
    ("image", r"\b(?<!disk )images?\b|\b(tiff|texture)\b"),
    ("font", r"\bfont\b"),
    ("model", r"\b(3d (model|scene)|usd file|stl file)\b"),
    ("media", r"^(processing|parsing|playing|opening)\b.*\b(audio|video|movie)\b"),
])
# "Processing a maliciously crafted file" and "A remote attacker may ...": the component says what it reads.
CONTENT_COMP = _rules([
    ("model", r"^model i/o$|scenekit|realitykit|^arkit$"),
    ("image", r"^imageio$|applejpeg|rawcamera|libwebp|^core image$|libtiff|openexr"),
    ("media", r"audio|coremedia|appleavd|avevideo|videotoolbox|corevideo|libflac"),
    ("font", r"fontparser|coretext"),
])
FILE = re.compile(r"^(processing|parsing|opening|playing|unpacking|extracting|mounting)\b.*\b"
                  r"(files?|archive|document|plist|pdf|database|asset catalog|disk image)\b|"
                  r"^(files|an? (maliciously crafted )?(file|archive|disk image))\b", re.I)
REMOTE = re.compile(r"^an? remote (user|attacker)", re.I)
# A "remote" attacker: what the component reads or which radio it uses is not what Apple says.
REMOTE_COMP = _rules([
    ("message", r"^messages$|imessage|^mail\b|imtranscoder|facetime|callkit|calling framework"),
    # Content can arrive in many ways here, and Apple does not name one.
    ("", r"^metal$|libxml|expat|sqlite|coreui|coregraphics|launchservices|textkit|apfs|itunes store|app store|apple intelligence|calendar"),
])
ENGINE = re.compile(r"webkit|webrtc|javascriptcore|^angle$|libxslt|safari", re.I)
MEMORY_EFFECT = re.compile(r"arbitrary code|memory corruption|terminat|crash|denial", re.I)


def via_of(impact, comp, surface):
    """Apple's "Impact" sentence, component and Hisn's surface -> how the bug is reached, "" when Apple does not say."""
    impact, comp = impact or "", comp or ""
    key = _first(ATTACKER_RULES, impact, "") or _first(VIA_RULES, impact, "")
    if key and key != "media":
        return key
    engine = surface == "web" and ENGINE.search(comp)
    if FILE.search(impact) and not (engine and "document" in impact):
        got = _first(CONTENT_COMP, comp, key or "file")
        return "file" if "media file" in impact and got in ("model", "font") else got   # neither is a media file
    if key:
        return key
    if engine and MEMORY_EFFECT.search(impact) or engine and "document" in impact:
        return "web"
    if REMOTE.search(impact):
        return "web" if engine else _first(REMOTE_COMP, comp, "network")
    return ""


# ---------------------------------------------------------------- impact: only where impact_of() is "Other" or less exact
IMPACT_MORE = _rules([
    ("Crash / denial of service", r"system shutdown|unexpectedly restart"),
    ("Memory corruption", r"out[- ]of[- ]bounds write|copy-on-write memory|memory shared between|memory modification"),
    ("Web sandbox escape", r"restricted web content outside the sandbox"),
    ("Cross-origin / script injection", r"iframe sandboxing|one origin may be sent|command injection|another website"),
    ("Installed app list", r"installed apps|(apps|applications) a user has installed"),
    # Captured without consent, or without a sign that the user can see.
    ("Camera, microphone or input capture", r"microphone|record (audio|the screen)|access the camera|capture a user's screen|"
                                            r"keystrokes|send audio and video|muting a call"),
    ("Privacy preference bypass", r"access (to )?(bluetooth|local network)\b|permissions granted to this app"),
    # A protection that exists is off, incomplete or not used.
    ("Protection not applied", r"remote (images|content)|app firewall setting|quarantine flag|lockdown mode|"
                               r"stolen device protection|app transport security|hide my email|fail to lock|unable to delete"),
    ("Security check bypass", r"(without|after failing) authentication|via face id|arbitrary (entitlements|extended key usages)|"
                              r"establish a pairing|without pairing"),
    # Something is done in the user's name.
    ("Unauthorized action", r"send messages without|run arbitrary shortcuts|initiate (calls|facetime calls)|add contacts|"
                            r"modify other apps|create a bookmark|(delete credentials|state of the keychain)|auto-answer|"
                            r"restricted network settings|hijack clipboard|restricted system interfaces|sign in with apple|"
                            r"trust relationship to download|url redirection"),
    ("File system access", r"protected system files|(access|to) .{0,20}files\b|system configuration files|file permissions|"
                           r"network volumes"),
    ("Data exposure", r"notes attachments|browsing history|safari (history|bookmarks)|keychain|usernames|ios backups|"
                      r"across reinstalls|plaintext|deleted|marked for deletion|messages (in that group|sent before)|"
                      r"receive its messages|exfiltrate|password fields|locked notes|visited a given link|credentials"),
])


# The most serious effect counts, and these are clearer than what impact_of() finds first.
IMPACT_FIRST = _rules([
    ("Memory corruption", r"corrupt coprocessor memory"),
    ("Memory disclosure", r"potentially disclose memory contents|or (disclose|disclosure of) process memory|disclose internal states"),
    ("Privilege escalation", r"arbitrary code with system privileges"),
])
WITHOUT_UNLOCK = re.compile(r"(hidden photos album|private browsing tabs|deleted photo|recent photos) .*without authentication", re.I)


# impact_of() calls these "Data exposure", which is true but says less.
NARROWER = _rules([
    ("Installed app list", r"installed apps|(apps|applications) a user has installed"),
    ("Protection not applied", r"remote (images|content)"),
])


def impact_more(impact, value="Other"):
    """A better value than impact_of() in build_db.py, which also decides about the status and therefore stays as it is."""
    if WITHOUT_UNLOCK.search(impact or ""):
        return "Lock screen / physical access"
    value = _first(IMPACT_FIRST, impact or "", value)
    if value == "Data exposure":
        return _first(NARROWER, impact or "", value)
    return _first(IMPACT_MORE, impact or "", "Other") if value == "Other" else value
