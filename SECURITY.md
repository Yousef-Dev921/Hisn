# Security policy

Report vulnerabilities in Hisn through [GitHub's private report form](https://github.com/Yousef-Dev921/Hisn/security/advisories/new) (Security → Report a vulnerability), not in a public issue. Include the Hisn version, device, iOS version and the impact. A description or a crash log is enough: no proof of concept is needed, and do not attach working exploits.

Hisn has one maintainer. Reports are read when possible; no response time is promised.

In scope:

- a web page, app, message or file that turns Hisn off, bypasses one of its checks, or crashes an app through Hisn
- privilege escalation through `hisnctl`, the launchd jobs or the package scripts
- a CVE that is shown as Blocked or Patched and is not

Out of scope: bugs in iOS, the jailbreak or other tweaks, and attackers who already have root or kernel access.
