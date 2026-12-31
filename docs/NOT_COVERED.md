[Hisn](../README.md) · [CVE list](COVERAGE.md) · [Supported versions](VERSIONS.md) · [Design](DESIGN.md) · [Testing](TESTING.md) · [Adding a patch](ADDING_A_FIX.md) · [CVE database](../db/README.md)

# CVEs that Hisn does not cover

Generated from [`db/hisn-db.json`](../db/hisn-db.json) (2026-12-25) with `db/tools/make_coverage.py`. Do not edit manually.

These 2009 CVEs are open on at least one supported iOS version, and only an iOS update fixes them. [COVERAGE.md](COVERAGE.md) lists the CVEs that Hisn covers and explains the [types of bugs and impacts](COVERAGE.md#types-of-bugs-and-impacts). ⚠️ means exploited in the wild. CVEs that Hisn covers only on some iOS versions are not listed here; for your version, see the Vulnerability Report in Settings or `hisnctl audit --all`.

† marks the 132 CVEs with general hardening: Hisn turns off a feature or a compiler, but nothing shows that this affects the CVE, so it does not count as protection.

Apple mostly names only "WebKit". Where a feature of it is named here, Hisn found it in the fix in WebKit's source; it is not Apple's statement. The type of bug of CVE-2025-6558 is from its public CVE record.

## Kernel

The core of iOS, which controls memory, hardware and all running apps.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Memory Error | Kernel Memory Access | 18.7.2, 26.1 |
| ⚠️ [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Memory Error | Memory Corruption | 18.7.2, 26.1 |
| ⚠️ [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Memory Error | Security Check Bypass | 16.7.6, 17.4 |
| ⚠️ [CVE-2023-42824](https://nvd.nist.gov/vuln/detail/CVE-2023-42824) | Not Published | Privilege Escalation | 16.7.1, 17.0.3 |
| ⚠️ [CVE-2023-41992](https://nvd.nist.gov/vuln/detail/CVE-2023-41992) | Not Published | Privilege Escalation | 16.7, 17.0.1 |
| ⚠️ [CVE-2023-41974](https://nvd.nist.gov/vuln/detail/CVE-2023-41974) | Use After Free | Kernel Code Execution | 15.8.7, 17 |
| ⚠️ [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Not Published | Kernel Memory Access | 15.7.8, 16.6 |
| ⚠️ [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Integer Overflow | Kernel Code Execution | 15.7.7, 16.5.1 |
| ⚠️ [CVE-2022-48618](https://nvd.nist.gov/vuln/detail/CVE-2022-48618) | Not Published | Security Check Bypass | 16.2 |
| ⚠️ [CVE-2022-42827](https://nvd.nist.gov/vuln/detail/CVE-2022-42827) | Out-of-Bounds Write | Kernel Code Execution | 15.7.1, 16.1 |
| ⚠️ [CVE-2022-32917](https://nvd.nist.gov/vuln/detail/CVE-2022-32917) | Out-of-Bounds Access | Kernel Code Execution | 15.7, 16 |
| ⚠️ [CVE-2022-32894](https://nvd.nist.gov/vuln/detail/CVE-2022-32894) | Out-of-Bounds Write | Kernel Code Execution | 15.6.1 |
| [CVE-2026-145403](https://nvd.nist.gov/vuln/detail/CVE-2026-145403) | Use After Free | Kernel Memory Access | 27.3 |
| [CVE-2026-132537](https://nvd.nist.gov/vuln/detail/CVE-2026-132537) | Use After Free | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-132534](https://nvd.nist.gov/vuln/detail/CVE-2026-132534) | Race Condition | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132463](https://nvd.nist.gov/vuln/detail/CVE-2026-132463) | Double Free | Kernel Memory Access | 27.3 |
| [CVE-2026-132460](https://nvd.nist.gov/vuln/detail/CVE-2026-132460) | Integer Overflow | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-132439](https://nvd.nist.gov/vuln/detail/CVE-2026-132439) | Race Condition | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-132416](https://nvd.nist.gov/vuln/detail/CVE-2026-132416) | Logic Error | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-132409](https://nvd.nist.gov/vuln/detail/CVE-2026-132409) | Use After Free | Privilege Escalation | 27.3 |
| [CVE-2026-113987](https://nvd.nist.gov/vuln/detail/CVE-2026-113987) | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-113926](https://nvd.nist.gov/vuln/detail/CVE-2026-113926) | Memory Error | Security Check Bypass | 26.7.4, 27.3 |
| [CVE-2026-112698](https://nvd.nist.gov/vuln/detail/CVE-2026-112698) | Memory Error | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112694](https://nvd.nist.gov/vuln/detail/CVE-2026-112694) | Out-of-Bounds Write | Kernel Memory Access | 26.7.4, 27.2 |
| [CVE-2026-112679](https://nvd.nist.gov/vuln/detail/CVE-2026-112679) | Use After Free | Kernel Memory Access | 27.2 |
| [CVE-2026-112665](https://nvd.nist.gov/vuln/detail/CVE-2026-112665) | Unprotected Data | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112657](https://nvd.nist.gov/vuln/detail/CVE-2026-112657) | Uninitialized Memory | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112624](https://nvd.nist.gov/vuln/detail/CVE-2026-112624) | Not Published | Privacy Permission Bypass | 26.7.2, 27.2 |
| [CVE-2026-112606](https://nvd.nist.gov/vuln/detail/CVE-2026-112606) | Type Confusion | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112576](https://nvd.nist.gov/vuln/detail/CVE-2026-112576) | Memory Error | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112549](https://nvd.nist.gov/vuln/detail/CVE-2026-112549) | Out-of-Bounds Write | Kernel Memory Access | 26.7.4, 27.2 |
| [CVE-2026-112517](https://nvd.nist.gov/vuln/detail/CVE-2026-112517) | Use After Free | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112516](https://nvd.nist.gov/vuln/detail/CVE-2026-112516) | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112514](https://nvd.nist.gov/vuln/detail/CVE-2026-112514) | Use After Free | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112507](https://nvd.nist.gov/vuln/detail/CVE-2026-112507) | Out-of-Bounds Write | Kernel Memory Access | 27.2 |
| [CVE-2026-112501](https://nvd.nist.gov/vuln/detail/CVE-2026-112501) | Race Condition | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112490](https://nvd.nist.gov/vuln/detail/CVE-2026-112490) | Memory Error | Crash or Denial of Service | 26.7.4, 27.2 |
| [CVE-2026-112476](https://nvd.nist.gov/vuln/detail/CVE-2026-112476) | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112474](https://nvd.nist.gov/vuln/detail/CVE-2026-112474) | Use After Free | Kernel Memory Access | 27.2 |
| [CVE-2026-86964](https://nvd.nist.gov/vuln/detail/CVE-2026-86964) | Null Pointer Dereference | Crash or Denial of Service | 27 |
| [CVE-2026-86962](https://nvd.nist.gov/vuln/detail/CVE-2026-86962) | Double Free | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-86916](https://nvd.nist.gov/vuln/detail/CVE-2026-86916) | Use After Free | Kernel Code Execution | 26.7, 27 |
| [CVE-2026-86903](https://nvd.nist.gov/vuln/detail/CVE-2026-86903) | Out-of-Bounds Read | Kernel Memory Access | 27 |
| [CVE-2026-84630](https://nvd.nist.gov/vuln/detail/CVE-2026-84630) | Race Condition | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84622](https://nvd.nist.gov/vuln/detail/CVE-2026-84622) | Uninitialized Memory | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-84602](https://nvd.nist.gov/vuln/detail/CVE-2026-84602) | Type Confusion | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84599](https://nvd.nist.gov/vuln/detail/CVE-2026-84599) | Memory Error | Kernel Memory Access | 26.7.2, 27 |
| [CVE-2026-84566](https://nvd.nist.gov/vuln/detail/CVE-2026-84566) | Memory Error | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-84561](https://nvd.nist.gov/vuln/detail/CVE-2026-84561) | Double Free | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-84530](https://nvd.nist.gov/vuln/detail/CVE-2026-84530) | Unprotected Data | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-84521](https://nvd.nist.gov/vuln/detail/CVE-2026-84521) | Use After Free | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84507](https://nvd.nist.gov/vuln/detail/CVE-2026-84507) | Race Condition | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-84495](https://nvd.nist.gov/vuln/detail/CVE-2026-84495) | Use After Free | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-65415](https://nvd.nist.gov/vuln/detail/CVE-2026-65415) | Race Condition | Kernel Memory Access | 27 |
| [CVE-2026-65405](https://nvd.nist.gov/vuln/detail/CVE-2026-65405) | Uninitialized Memory | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-65402](https://nvd.nist.gov/vuln/detail/CVE-2026-65402) | Use After Free | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-65377](https://nvd.nist.gov/vuln/detail/CVE-2026-65377) | Memory Error | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-65371](https://nvd.nist.gov/vuln/detail/CVE-2026-65371) | Unprotected Data | Kernel Memory Access | 26.6 |
| [CVE-2026-65360](https://nvd.nist.gov/vuln/detail/CVE-2026-65360) | Race Condition | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-65359](https://nvd.nist.gov/vuln/detail/CVE-2026-65359) | Out-of-Bounds Read | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-65358](https://nvd.nist.gov/vuln/detail/CVE-2026-65358) | Race Condition | Crash or Denial of Service | 27 |
| [CVE-2026-65357](https://nvd.nist.gov/vuln/detail/CVE-2026-65357) | Memory Error | Kernel Memory Access | 26.6 |
| [CVE-2026-65350](https://nvd.nist.gov/vuln/detail/CVE-2026-65350) | Use After Free | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-65349](https://nvd.nist.gov/vuln/detail/CVE-2026-65349) | Out-of-Bounds Read | Kernel Memory Access | 26.6.1 |
| [CVE-2026-65343](https://nvd.nist.gov/vuln/detail/CVE-2026-65343) | Use After Free | Crash or Denial of Service | 26.6.1 |
| [CVE-2026-65330](https://nvd.nist.gov/vuln/detail/CVE-2026-65330) | Memory Error | Kernel Memory Access | 26.6.1 |
| [CVE-2026-64775](https://nvd.nist.gov/vuln/detail/CVE-2026-64775) | Uninitialized Memory | Crash or Denial of Service | 26.6 |
| [CVE-2026-64751](https://nvd.nist.gov/vuln/detail/CVE-2026-64751) | Use After Free | Kernel Memory Access | 26.6 |
| [CVE-2026-64749](https://nvd.nist.gov/vuln/detail/CVE-2026-64749) | Memory Error | Kernel Memory Access | 18.7.10, 26.6 |
| [CVE-2026-64744](https://nvd.nist.gov/vuln/detail/CVE-2026-64744) | Unprotected Data | Kernel Memory Access | 18.7.10 |
| [CVE-2026-64735](https://nvd.nist.gov/vuln/detail/CVE-2026-64735) | User Interface Error | Security Check Bypass | 18.7.10, 26.6 |
| [CVE-2026-64729](https://nvd.nist.gov/vuln/detail/CVE-2026-64729) | Use After Free | Crash or Denial of Service | 26.6 |
| [CVE-2026-64723](https://nvd.nist.gov/vuln/detail/CVE-2026-64723) | Logic Error | Data Exposure | 18.7.10 |
| [CVE-2026-64721](https://nvd.nist.gov/vuln/detail/CVE-2026-64721) | Not Published | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-64720](https://nvd.nist.gov/vuln/detail/CVE-2026-64720) | Race Condition | Crash or Denial of Service | 26.6 |
| [CVE-2026-64717](https://nvd.nist.gov/vuln/detail/CVE-2026-64717) | Race Condition | Kernel Memory Access | 18.7.10, 26.6 |
| [CVE-2026-64709](https://nvd.nist.gov/vuln/detail/CVE-2026-64709) | Memory Error | Kernel Memory Access | 18.7.10, 26.6 |
| [CVE-2026-64700](https://nvd.nist.gov/vuln/detail/CVE-2026-64700) | Use After Free | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43822](https://nvd.nist.gov/vuln/detail/CVE-2026-43822) | Use After Free | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43817](https://nvd.nist.gov/vuln/detail/CVE-2026-43817) | Out-of-Bounds Read | Crash or Denial of Service | 26.6 |
| [CVE-2026-43816](https://nvd.nist.gov/vuln/detail/CVE-2026-43816) | Out-of-Bounds Write | Crash or Denial of Service | 26.6 |
| [CVE-2026-43814](https://nvd.nist.gov/vuln/detail/CVE-2026-43814) | Use After Free | Crash or Denial of Service | 26.6 |
| [CVE-2026-43810](https://nvd.nist.gov/vuln/detail/CVE-2026-43810) | Memory Error | Kernel Memory Access | 18.7.10, 26.6 |
| [CVE-2026-43809](https://nvd.nist.gov/vuln/detail/CVE-2026-43809) | Out-of-Bounds Read | Crash or Denial of Service | 18.7.10 |
| [CVE-2026-43808](https://nvd.nist.gov/vuln/detail/CVE-2026-43808) | Use After Free | Crash or Denial of Service | 26.6 |
| [CVE-2026-43799](https://nvd.nist.gov/vuln/detail/CVE-2026-43799) | Use After Free | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43778](https://nvd.nist.gov/vuln/detail/CVE-2026-43778) | Use After Free | Kernel Memory Access | 18.7.10, 26.6 |
| [CVE-2026-43769](https://nvd.nist.gov/vuln/detail/CVE-2026-43769) | Integer Overflow | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43757](https://nvd.nist.gov/vuln/detail/CVE-2026-43757) | Out-of-Bounds Read | Crash or Denial of Service | 18.7.10 |
| [CVE-2026-43754](https://nvd.nist.gov/vuln/detail/CVE-2026-43754) | Unprotected Data | Kernel Memory Access | 18.7.10 |
| [CVE-2026-43739](https://nvd.nist.gov/vuln/detail/CVE-2026-43739) | Out-of-Bounds Write | Crash or Denial of Service | 26.6 |
| [CVE-2026-43724](https://nvd.nist.gov/vuln/detail/CVE-2026-43724) | Input Validation Error | Kernel Memory Access | 18.7.10, 26.5.2 |
| [CVE-2026-43722](https://nvd.nist.gov/vuln/detail/CVE-2026-43722) | Input Validation Error | Kernel Memory Access | 18.7.10, 26.5.2 |
| [CVE-2026-43689](https://nvd.nist.gov/vuln/detail/CVE-2026-43689) | Permission Error | Privilege Escalation | 26.7, 27 |
| [CVE-2026-43687](https://nvd.nist.gov/vuln/detail/CVE-2026-43687) | Memory Error | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-43686](https://nvd.nist.gov/vuln/detail/CVE-2026-43686) | Use After Free | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-43684](https://nvd.nist.gov/vuln/detail/CVE-2026-43684) | Use After Free | Kernel Memory Access | 26.7 |
| [CVE-2026-43654](https://nvd.nist.gov/vuln/detail/CVE-2026-43654) | Memory Error | Kernel Memory Access | 18.7.9, 26.5 |
| [CVE-2026-39868](https://nvd.nist.gov/vuln/detail/CVE-2026-39868) | Input Validation Error | Kernel Memory Access | 18.7.10, 26.5.2 |
| [CVE-2026-28987](https://nvd.nist.gov/vuln/detail/CVE-2026-28987) | Unprotected Data | Kernel Memory Access | 18.7.9, 26.5 |
| [CVE-2026-28986](https://nvd.nist.gov/vuln/detail/CVE-2026-28986) | Race Condition | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28972](https://nvd.nist.gov/vuln/detail/CVE-2026-28972) | Out-of-Bounds Write | Kernel Memory Access | 18.7.9, 26.5 |
| [CVE-2026-28968](https://nvd.nist.gov/vuln/detail/CVE-2026-28968) | Out-of-Bounds Write | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-28954](https://nvd.nist.gov/vuln/detail/CVE-2026-28954) | Signature Check Error | Security Check Bypass | 18.7.9 |
| [CVE-2026-28952](https://nvd.nist.gov/vuln/detail/CVE-2026-28952) | Integer Overflow | Crash or Denial of Service | 18.7.9 |
| [CVE-2026-28951](https://nvd.nist.gov/vuln/detail/CVE-2026-28951) | Permission Error | Privilege Escalation | 18.7.9, 26.5 |
| [CVE-2026-28935](https://nvd.nist.gov/vuln/detail/CVE-2026-28935) | Memory Error | Kernel Memory Access | 26.6.1 |
| [CVE-2026-28931](https://nvd.nist.gov/vuln/detail/CVE-2026-28931) | Buffer Overflow | Kernel Memory Access | 26.6 |
| [CVE-2026-28897](https://nvd.nist.gov/vuln/detail/CVE-2026-28897) | Buffer Overflow | Kernel Memory Access | 18.7.9, 26.5 |
| [CVE-2026-28868](https://nvd.nist.gov/vuln/detail/CVE-2026-28868) | Unprotected Data | Kernel Memory Access | 18.7.7, 26.4 |
| [CVE-2026-28867](https://nvd.nist.gov/vuln/detail/CVE-2026-28867) | Authentication Error | Kernel Memory Access | 18.7.7, 26.4 |
| [CVE-2026-20698](https://nvd.nist.gov/vuln/detail/CVE-2026-20698) | Memory Error | Kernel Memory Access | 26.4 |
| [CVE-2026-20687](https://nvd.nist.gov/vuln/detail/CVE-2026-20687) | Use After Free | Kernel Memory Access | 18.7.7, 26.4 |
| [CVE-2026-20671](https://nvd.nist.gov/vuln/detail/CVE-2026-20671) | Logic Error | Network Interception | 18.7.5, 26.3 |
| [CVE-2026-20654](https://nvd.nist.gov/vuln/detail/CVE-2026-20654) | Memory Error | Crash or Denial of Service | 26.3 |
| [CVE-2026-20626](https://nvd.nist.gov/vuln/detail/CVE-2026-20626) | Not Published | Privilege Escalation | 26.3 |
| [CVE-2025-46285](https://nvd.nist.gov/vuln/detail/CVE-2025-46285) | Integer Overflow | Privilege Escalation | 18.7.3, 26.2 |
| [CVE-2025-43512](https://nvd.nist.gov/vuln/detail/CVE-2025-43512) | Logic Error | Privilege Escalation | 18.7.3 |
| [CVE-2025-43398](https://nvd.nist.gov/vuln/detail/CVE-2025-43398) | Memory Error | Crash or Denial of Service | 18.7.2, 26.1 |
| [CVE-2025-43359](https://nvd.nist.gov/vuln/detail/CVE-2025-43359) | Logic Error | Other | 18.7, 26 |
| [CVE-2025-43345](https://nvd.nist.gov/vuln/detail/CVE-2025-43345) | Logic Error | Data Exposure | 18.7, 26 |
| [CVE-2025-43282](https://nvd.nist.gov/vuln/detail/CVE-2025-43282) | Double Free | Crash or Denial of Service | 17.7.9, 18.6 |
| [CVE-2025-31241](https://nvd.nist.gov/vuln/detail/CVE-2025-31241) | Double Free | Crash or Denial of Service | 17.7.7, 18.5 |
| [CVE-2025-31219](https://nvd.nist.gov/vuln/detail/CVE-2025-31219) | Memory Error | Kernel Memory Access | 17.7.7, 18.5 |
| [CVE-2025-30432](https://nvd.nist.gov/vuln/detail/CVE-2025-30432) | Logic Error | Security Check Bypass | 17.7.6, 18.4 |
| [CVE-2025-24224](https://nvd.nist.gov/vuln/detail/CVE-2025-24224) | Not Published | Crash or Denial of Service | 17.7.9, 18.5 |
| [CVE-2025-24203](https://nvd.nist.gov/vuln/detail/CVE-2025-24203) | Not Published | File Access | 17.7.6, 18.4 |
| [CVE-2025-24159](https://nvd.nist.gov/vuln/detail/CVE-2025-24159) | Input Validation Error | Kernel Code Execution | 17.7.4, 18.3 |
| [CVE-2025-24144](https://nvd.nist.gov/vuln/detail/CVE-2025-24144) | Unprotected Data | Kernel Memory Access | 17.7.7, 18.3 |
| [CVE-2025-24118](https://nvd.nist.gov/vuln/detail/CVE-2025-24118) | Memory Error | Kernel Memory Access | 17.7.4 |
| [CVE-2025-24107](https://nvd.nist.gov/vuln/detail/CVE-2025-24107) | Permission Error | Privilege Escalation | 18.3 |
| [CVE-2024-54510](https://nvd.nist.gov/vuln/detail/CVE-2024-54510) | Race Condition | Kernel Memory Access | 17.7.3, 18.2 |
| [CVE-2024-54507](https://nvd.nist.gov/vuln/detail/CVE-2024-54507) | Type Confusion | Kernel Memory Access | 18.2 |
| [CVE-2024-54494](https://nvd.nist.gov/vuln/detail/CVE-2024-54494) | Race Condition | Security Check Bypass | 17.7.3, 18.2 |
| [CVE-2024-54468](https://nvd.nist.gov/vuln/detail/CVE-2024-54468) | Not Published | Sandbox Escape | 17.7.3, 18.2 |
| [CVE-2024-44245](https://nvd.nist.gov/vuln/detail/CVE-2024-44245) | Memory Error | Kernel Memory Access | 17.7.3, 18.2 |
| [CVE-2024-44239](https://nvd.nist.gov/vuln/detail/CVE-2024-44239) | Unprotected Data | Kernel Memory Access | 17.7.1, 18.1 |
| [CVE-2024-44191](https://nvd.nist.gov/vuln/detail/CVE-2024-44191) | Not Published | Privacy Permission Bypass | 17.7, 18 |
| [CVE-2024-44165](https://nvd.nist.gov/vuln/detail/CVE-2024-44165) | Logic Error | Network Interception | 17.7, 18 |
| [CVE-2024-40788](https://nvd.nist.gov/vuln/detail/CVE-2024-40788) | Type Confusion | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2024-27863](https://nvd.nist.gov/vuln/detail/CVE-2024-27863) | Unprotected Data | Kernel Memory Access | 17.6 |
| [CVE-2024-27840](https://nvd.nist.gov/vuln/detail/CVE-2024-27840) | Memory Error | Security Check Bypass | 16.7.8, 17.5 |
| [CVE-2024-27823](https://nvd.nist.gov/vuln/detail/CVE-2024-27823) | Race Condition | Spoofing | 16.7.8, 17.5 |
| [CVE-2024-27818](https://nvd.nist.gov/vuln/detail/CVE-2024-27818) | Memory Error | Code Execution | 16.7.8, 17.5 |
| [CVE-2024-27815](https://nvd.nist.gov/vuln/detail/CVE-2024-27815) | Out-of-Bounds Write | Kernel Code Execution | 17.5 |
| [CVE-2024-23265](https://nvd.nist.gov/vuln/detail/CVE-2024-23265) | Memory Error | Kernel Memory Access | 16.7.6, 17.4 |
| [CVE-2024-23235](https://nvd.nist.gov/vuln/detail/CVE-2024-23235) | Race Condition | Data Exposure | 16.7.6, 17.4 |
| [CVE-2024-23208](https://nvd.nist.gov/vuln/detail/CVE-2024-23208) | Memory Error | Kernel Code Execution | 17.3 |
| [CVE-2023-42914](https://nvd.nist.gov/vuln/detail/CVE-2023-42914) | Memory Error | Sandbox Escape | 16.7.3, 17.2 |
| [CVE-2023-42870](https://nvd.nist.gov/vuln/detail/CVE-2023-42870) | Use After Free | Kernel Code Execution | 17 |
| [CVE-2023-42849](https://nvd.nist.gov/vuln/detail/CVE-2023-42849) | Memory Error | Security Check Bypass | 16.7.2, 17.1 |
| [CVE-2023-41995](https://nvd.nist.gov/vuln/detail/CVE-2023-41995) | Use After Free | Kernel Code Execution | 16.6, 17 |
| [CVE-2023-41984](https://nvd.nist.gov/vuln/detail/CVE-2023-41984) | Memory Error | Kernel Code Execution | 16.7, 17 |
| [CVE-2023-41981](https://nvd.nist.gov/vuln/detail/CVE-2023-41981) | Memory Error | Security Check Bypass | 16.7, 17 |
| [CVE-2023-41060](https://nvd.nist.gov/vuln/detail/CVE-2023-41060) | Type Confusion | Kernel Code Execution | 17 |
| [CVE-2023-40429](https://nvd.nist.gov/vuln/detail/CVE-2023-40429) | Permission Error | Data Exposure | 17 |
| [CVE-2023-38604](https://nvd.nist.gov/vuln/detail/CVE-2023-38604) | Out-of-Bounds Write | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-38603](https://nvd.nist.gov/vuln/detail/CVE-2023-38603) | Not Published | Crash or Denial of Service | 15.7.8, 16.6 |
| [CVE-2023-38598](https://nvd.nist.gov/vuln/detail/CVE-2023-38598) | Use After Free | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-38590](https://nvd.nist.gov/vuln/detail/CVE-2023-38590) | Buffer Overflow | Kernel Memory Access | 15.7.8, 16.6 |
| [CVE-2023-38425](https://nvd.nist.gov/vuln/detail/CVE-2023-38425) | Memory Error | Kernel Code Execution | 16.6 |
| [CVE-2023-38424](https://nvd.nist.gov/vuln/detail/CVE-2023-38424) | Memory Error | Kernel Code Execution | 16.6 |
| [CVE-2023-38410](https://nvd.nist.gov/vuln/detail/CVE-2023-38410) | Not Published | Privilege Escalation | 16.6 |
| [CVE-2023-38261](https://nvd.nist.gov/vuln/detail/CVE-2023-38261) | Memory Error | Kernel Code Execution | 16.6 |
| [CVE-2023-37285](https://nvd.nist.gov/vuln/detail/CVE-2023-37285) | Out-of-Bounds Read | Kernel Code Execution | 15.7.8 |
| [CVE-2023-36495](https://nvd.nist.gov/vuln/detail/CVE-2023-36495) | Integer Overflow | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-35993](https://nvd.nist.gov/vuln/detail/CVE-2023-35993) | Use After Free | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-32734](https://nvd.nist.gov/vuln/detail/CVE-2023-32734) | Memory Error | Kernel Code Execution | 16.6 |
| [CVE-2023-32441](https://nvd.nist.gov/vuln/detail/CVE-2023-32441) | Memory Error | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-32433](https://nvd.nist.gov/vuln/detail/CVE-2023-32433) | Use After Free | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-32424](https://nvd.nist.gov/vuln/detail/CVE-2023-32424) | Memory Error | Security Check Bypass | 16.4 |
| [CVE-2023-32413](https://nvd.nist.gov/vuln/detail/CVE-2023-32413) | Race Condition | Privilege Escalation | 15.7.6, 16.5 |
| [CVE-2023-32398](https://nvd.nist.gov/vuln/detail/CVE-2023-32398) | Use After Free | Kernel Code Execution | 15.7.6, 16.5 |
| [CVE-2023-32381](https://nvd.nist.gov/vuln/detail/CVE-2023-32381) | Use After Free | Kernel Code Execution | 16.6 |
| [CVE-2023-28200](https://nvd.nist.gov/vuln/detail/CVE-2023-28200) | Input Validation Error | Kernel Memory Access | 15.7.4 |
| [CVE-2023-28187](https://nvd.nist.gov/vuln/detail/CVE-2023-28187) | Not Published | Crash or Denial of Service | 16.4 |
| [CVE-2023-28185](https://nvd.nist.gov/vuln/detail/CVE-2023-28185) | Integer Overflow | Crash or Denial of Service | 15.7.4, 16.4 |
| [CVE-2023-27969](https://nvd.nist.gov/vuln/detail/CVE-2023-27969) | Use After Free | Kernel Code Execution | 15.7.4, 16.4 |
| [CVE-2023-27941](https://nvd.nist.gov/vuln/detail/CVE-2023-27941) | Input Validation Error | Kernel Memory Access | 15.7.4 |
| [CVE-2023-27940](https://nvd.nist.gov/vuln/detail/CVE-2023-27940) | Permission Error | Data Exposure | 15.7.6 |
| [CVE-2023-27933](https://nvd.nist.gov/vuln/detail/CVE-2023-27933) | Memory Error | Kernel Code Execution | 16.4 |
| [CVE-2023-27930](https://nvd.nist.gov/vuln/detail/CVE-2023-27930) | Type Confusion | Kernel Code Execution | 16.5 |
| [CVE-2023-23536](https://nvd.nist.gov/vuln/detail/CVE-2023-23536) | Out-of-Bounds Access | Kernel Code Execution | 15.7.4, 16.4 |
| [CVE-2023-23514](https://nvd.nist.gov/vuln/detail/CVE-2023-23514) | Use After Free | Kernel Code Execution | 16.3.1 |
| [CVE-2023-23504](https://nvd.nist.gov/vuln/detail/CVE-2023-23504) | Memory Error | Kernel Code Execution | 15.7.3, 16.3 |
| [CVE-2023-23502](https://nvd.nist.gov/vuln/detail/CVE-2023-23502) | Unprotected Data | Kernel Memory Access | 16.3 |
| [CVE-2023-23500](https://nvd.nist.gov/vuln/detail/CVE-2023-23500) | Memory Error | Kernel Memory Access | 15.7.3, 16.3 |
| [CVE-2022-46712](https://nvd.nist.gov/vuln/detail/CVE-2022-46712) | Use After Free | Kernel Code Execution | 16.1 |
| [CVE-2022-46701](https://nvd.nist.gov/vuln/detail/CVE-2022-46701) | Out-of-Bounds Access | Kernel Code Execution | 16.2 |
| [CVE-2022-46689](https://nvd.nist.gov/vuln/detail/CVE-2022-46689) | Race Condition | Kernel Code Execution | 15.7.2, 16.2 |
| [CVE-2022-43454](https://nvd.nist.gov/vuln/detail/CVE-2022-43454) | Double Free | Kernel Code Execution | 16.2 |
| [CVE-2022-42845](https://nvd.nist.gov/vuln/detail/CVE-2022-42845) | Memory Error | Kernel Code Execution | 16.2 |
| [CVE-2022-42844](https://nvd.nist.gov/vuln/detail/CVE-2022-42844) | Memory Error | Sandbox Escape | 16.2 |
| [CVE-2022-42842](https://nvd.nist.gov/vuln/detail/CVE-2022-42842) | Memory Error | Kernel Code Execution | 16.2 |
| [CVE-2022-42808](https://nvd.nist.gov/vuln/detail/CVE-2022-42808) | Out-of-Bounds Write | Kernel Code Execution | 16.1 |
| [CVE-2022-42803](https://nvd.nist.gov/vuln/detail/CVE-2022-42803) | Race Condition | Kernel Code Execution | 15.7.1, 16.1 |
| [CVE-2022-42801](https://nvd.nist.gov/vuln/detail/CVE-2022-42801) | Logic Error | Kernel Code Execution | 15.7.1, 16.1 |
| [CVE-2022-32944](https://nvd.nist.gov/vuln/detail/CVE-2022-32944) | Memory Error | Kernel Code Execution | 15.7.1, 16.1 |
| [CVE-2022-32926](https://nvd.nist.gov/vuln/detail/CVE-2022-32926) | Out-of-Bounds Access | Kernel Code Execution | 15.7.1, 16.1 |
| [CVE-2022-32924](https://nvd.nist.gov/vuln/detail/CVE-2022-32924) | Memory Error | Kernel Code Execution | 16.1 |
| [CVE-2022-32916](https://nvd.nist.gov/vuln/detail/CVE-2022-32916) | Out-of-Bounds Read | Kernel Memory Access | 16 |
| [CVE-2022-32914](https://nvd.nist.gov/vuln/detail/CVE-2022-32914) | Use After Free | Kernel Code Execution | 16 |
| [CVE-2022-32911](https://nvd.nist.gov/vuln/detail/CVE-2022-32911) | Memory Error | Kernel Code Execution | 15.7, 16 |
| [CVE-2022-32866](https://nvd.nist.gov/vuln/detail/CVE-2022-32866) | Memory Error | Kernel Code Execution | 16 |
| [CVE-2022-32864](https://nvd.nist.gov/vuln/detail/CVE-2022-32864) | Memory Error | Kernel Memory Access | 15.7, 16 |
| [CVE-2022-32844](https://nvd.nist.gov/vuln/detail/CVE-2022-32844) | Logic Error | Security Check Bypass | 15.6 |
| [CVE-2022-32817](https://nvd.nist.gov/vuln/detail/CVE-2022-32817) | Out-of-Bounds Read | Kernel Memory Access | 15.6 |
| [CVE-2022-32815](https://nvd.nist.gov/vuln/detail/CVE-2022-32815) | Memory Error | Kernel Code Execution | 15.6 |
| [CVE-2022-32813](https://nvd.nist.gov/vuln/detail/CVE-2022-32813) | Memory Error | Kernel Code Execution | 15.6 |
| [CVE-2022-26765](https://nvd.nist.gov/vuln/detail/CVE-2022-26765) | Race Condition | Security Check Bypass | 15.5 |
| [CVE-2022-26764](https://nvd.nist.gov/vuln/detail/CVE-2022-26764) | Memory Error | Security Check Bypass | 15.5 |
| [CVE-2022-26757](https://nvd.nist.gov/vuln/detail/CVE-2022-26757) | Use After Free | Kernel Code Execution | 15.5 |
| [CVE-2022-26714](https://nvd.nist.gov/vuln/detail/CVE-2022-26714) | Memory Error | Kernel Code Execution | 15.5 |
| [CVE-2022-22640](https://nvd.nist.gov/vuln/detail/CVE-2022-22640) | Memory Error | Kernel Code Execution | 15.4 |
| [CVE-2022-22638](https://nvd.nist.gov/vuln/detail/CVE-2022-22638) | Null Pointer Dereference | Crash or Denial of Service | 15.4 |
| [CVE-2022-22632](https://nvd.nist.gov/vuln/detail/CVE-2022-22632) | Logic Error | Privilege Escalation | 15.4 |
| [CVE-2022-22615](https://nvd.nist.gov/vuln/detail/CVE-2022-22615) | Use After Free | Kernel Code Execution | 15.4 |
| [CVE-2022-22614](https://nvd.nist.gov/vuln/detail/CVE-2022-22614) | Use After Free | Kernel Code Execution | 15.4 |
| [CVE-2022-22613](https://nvd.nist.gov/vuln/detail/CVE-2022-22613) | Out-of-Bounds Write | Kernel Code Execution | 15.4 |
| [CVE-2022-22596](https://nvd.nist.gov/vuln/detail/CVE-2022-22596) | Memory Error | Kernel Code Execution | 15.4 |
| [CVE-2022-22593](https://nvd.nist.gov/vuln/detail/CVE-2022-22593) | Buffer Overflow | Kernel Code Execution | 15.3 |
| [CVE-2021-30993](https://nvd.nist.gov/vuln/detail/CVE-2021-30993) | Buffer Overflow | Code Execution | 15.2 |
| [CVE-2021-30980](https://nvd.nist.gov/vuln/detail/CVE-2021-30980) | Use After Free | Kernel Code Execution | 15.2 |
| [CVE-2021-30955](https://nvd.nist.gov/vuln/detail/CVE-2021-30955) | Race Condition | Kernel Code Execution | 15.2 |
| [CVE-2021-30949](https://nvd.nist.gov/vuln/detail/CVE-2021-30949) | Memory Error | Kernel Code Execution | 15.2 |
| [CVE-2021-30937](https://nvd.nist.gov/vuln/detail/CVE-2021-30937) | Memory Error | Kernel Code Execution | 15.2 |
| [CVE-2021-30927](https://nvd.nist.gov/vuln/detail/CVE-2021-30927) | Use After Free | Kernel Code Execution | 15.2 |
| [CVE-2021-30924](https://nvd.nist.gov/vuln/detail/CVE-2021-30924) | Denial of Service | Crash or Denial of Service | 15.1 |
| [CVE-2021-30916](https://nvd.nist.gov/vuln/detail/CVE-2021-30916) | Memory Error | Kernel Code Execution | 15.1 |
| [CVE-2021-30909](https://nvd.nist.gov/vuln/detail/CVE-2021-30909) | Memory Error | Kernel Code Execution | 15.1 |
| [CVE-2021-30886](https://nvd.nist.gov/vuln/detail/CVE-2021-30886) | Use After Free | Kernel Code Execution | 15.1 |
| [CVE-2019-5598](https://nvd.nist.gov/vuln/detail/CVE-2019-5598) | Not Published | Security Check Bypass | 26.7.2, 27 |

## ImageIO, AppleJPEG

Opens pictures in almost every app.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132546](https://nvd.nist.gov/vuln/detail/CVE-2026-132546) | ImageIO | Not Published | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132530](https://nvd.nist.gov/vuln/detail/CVE-2026-132530) | ImageIO | Uninitialized Memory | Memory Disclosure | 27.3 |
| [CVE-2026-132442](https://nvd.nist.gov/vuln/detail/CVE-2026-132442) | ImageIO | Out-of-Bounds Write | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132427](https://nvd.nist.gov/vuln/detail/CVE-2026-132427) | AppleJPEG | Buffer Overflow | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132426](https://nvd.nist.gov/vuln/detail/CVE-2026-132426) | AppleJPEG | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132424](https://nvd.nist.gov/vuln/detail/CVE-2026-132424) | AppleJPEG | Integer Overflow | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-113882](https://nvd.nist.gov/vuln/detail/CVE-2026-113882) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-112667](https://nvd.nist.gov/vuln/detail/CVE-2026-112667) | ImageIO | Buffer Overflow | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112664](https://nvd.nist.gov/vuln/detail/CVE-2026-112664) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112661](https://nvd.nist.gov/vuln/detail/CVE-2026-112661) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112650](https://nvd.nist.gov/vuln/detail/CVE-2026-112650) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112649](https://nvd.nist.gov/vuln/detail/CVE-2026-112649) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112648](https://nvd.nist.gov/vuln/detail/CVE-2026-112648) | ImageIO | Uninitialized Memory | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112645](https://nvd.nist.gov/vuln/detail/CVE-2026-112645) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112644](https://nvd.nist.gov/vuln/detail/CVE-2026-112644) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112641](https://nvd.nist.gov/vuln/detail/CVE-2026-112641) | ImageIO | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112636](https://nvd.nist.gov/vuln/detail/CVE-2026-112636) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112634](https://nvd.nist.gov/vuln/detail/CVE-2026-112634) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112633](https://nvd.nist.gov/vuln/detail/CVE-2026-112633) | ImageIO | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112632](https://nvd.nist.gov/vuln/detail/CVE-2026-112632) | ImageIO | Uninitialized Memory | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112631](https://nvd.nist.gov/vuln/detail/CVE-2026-112631) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112630](https://nvd.nist.gov/vuln/detail/CVE-2026-112630) | ImageIO | Uninitialized Memory | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112629](https://nvd.nist.gov/vuln/detail/CVE-2026-112629) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112627](https://nvd.nist.gov/vuln/detail/CVE-2026-112627) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112625](https://nvd.nist.gov/vuln/detail/CVE-2026-112625) | ImageIO | Integer Overflow | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112614](https://nvd.nist.gov/vuln/detail/CVE-2026-112614) | ImageIO | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112571](https://nvd.nist.gov/vuln/detail/CVE-2026-112571) | ImageIO | Uninitialized Memory | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112561](https://nvd.nist.gov/vuln/detail/CVE-2026-112561) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112560](https://nvd.nist.gov/vuln/detail/CVE-2026-112560) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.2 |
| [CVE-2026-112488](https://nvd.nist.gov/vuln/detail/CVE-2026-112488) | ImageIO | Buffer Overflow | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112463](https://nvd.nist.gov/vuln/detail/CVE-2026-112463) | ImageIO | Memory Error | Memory Corruption | 26.7.4, 27.2 |
| [CVE-2026-112452](https://nvd.nist.gov/vuln/detail/CVE-2026-112452) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.2 |
| [CVE-2026-112450](https://nvd.nist.gov/vuln/detail/CVE-2026-112450) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.2 |
| [CVE-2026-112435](https://nvd.nist.gov/vuln/detail/CVE-2026-112435) | ImageIO | Integer Overflow | Crash or Denial of Service | 26.7.4, 27.2 |
| [CVE-2026-112419](https://nvd.nist.gov/vuln/detail/CVE-2026-112419) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.2 |
| [CVE-2026-86975](https://nvd.nist.gov/vuln/detail/CVE-2026-86975) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 27 |
| [CVE-2026-86954](https://nvd.nist.gov/vuln/detail/CVE-2026-86954) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27 |
| [CVE-2026-86869](https://nvd.nist.gov/vuln/detail/CVE-2026-86869) | ImageIO | Out-of-Bounds Write | Crash or Denial of Service | 26.7 |
| [CVE-2026-84564](https://nvd.nist.gov/vuln/detail/CVE-2026-84564) | ImageIO | Uninitialized Memory | Memory Disclosure | 26.7, 27 |
| [CVE-2026-65395](https://nvd.nist.gov/vuln/detail/CVE-2026-65395) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7, 27 |
| [CVE-2026-65347](https://nvd.nist.gov/vuln/detail/CVE-2026-65347) | ImageIO | Not Published | Crash or Denial of Service | 26.6.1 |
| [CVE-2026-65346](https://nvd.nist.gov/vuln/detail/CVE-2026-65346) | ImageIO | Integer Overflow | Code Execution | 26.6.1 |
| [CVE-2026-64759](https://nvd.nist.gov/vuln/detail/CVE-2026-64759) | ImageIO | Integer Overflow | Code Execution | 26.7.2, 27 |
| [CVE-2026-64758](https://nvd.nist.gov/vuln/detail/CVE-2026-64758) | ImageIO | Out-of-Bounds Access | Crash or Denial of Service | 26.6 |
| [CVE-2026-64754](https://nvd.nist.gov/vuln/detail/CVE-2026-64754) | ImageIO | Out-of-Bounds Write | Crash or Denial of Service | 26.6 |
| [CVE-2026-64750](https://nvd.nist.gov/vuln/detail/CVE-2026-64750) | ImageIO | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27 |
| [CVE-2026-64716](https://nvd.nist.gov/vuln/detail/CVE-2026-64716) | ImageIO | Memory Error | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-64714](https://nvd.nist.gov/vuln/detail/CVE-2026-64714) | ImageIO | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10 |
| [CVE-2026-64693](https://nvd.nist.gov/vuln/detail/CVE-2026-64693) | ImageIO | Type Confusion | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43818](https://nvd.nist.gov/vuln/detail/CVE-2026-43818) | ImageIO | Integer Overflow | Code Execution | 18.7.10, 26.6 |
| [CVE-2026-43780](https://nvd.nist.gov/vuln/detail/CVE-2026-43780) | ImageIO | Integer Overflow | Crash or Denial of Service | 26.6 |
| [CVE-2026-43661](https://nvd.nist.gov/vuln/detail/CVE-2026-43661) | ImageIO | Buffer Overflow | Memory Corruption | 18.7.10, 26.5 |
| [CVE-2026-28990](https://nvd.nist.gov/vuln/detail/CVE-2026-28990) | ImageIO | Memory Error | Memory Corruption | 18.7.10, 26.5 |
| [CVE-2026-28977](https://nvd.nist.gov/vuln/detail/CVE-2026-28977) | ImageIO | Out-of-Bounds Access | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28956](https://nvd.nist.gov/vuln/detail/CVE-2026-28956) | AppleJPEG | Memory Error | Memory Corruption | 26.5 |
| [CVE-2026-20675](https://nvd.nist.gov/vuln/detail/CVE-2026-20675) | ImageIO | Out-of-Bounds Access | Data Exposure | 18.7.5, 26.3 |
| [CVE-2026-20634](https://nvd.nist.gov/vuln/detail/CVE-2026-20634) | ImageIO | Memory Error | Memory Disclosure | 18.7.5, 26.3 |
| [CVE-2026-1837](https://nvd.nist.gov/vuln/detail/CVE-2026-1837) | AppleJPEG | Not Published | Crash or Denial of Service | 26.5 |
| [CVE-2025-64505](https://nvd.nist.gov/vuln/detail/CVE-2025-64505) | ImageIO | Not Published | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2025-43539](https://nvd.nist.gov/vuln/detail/CVE-2025-43539) | AppleJPEG | Out-of-Bounds Access | Memory Corruption | 18.7.3, 26.2 |
| [CVE-2025-43338](https://nvd.nist.gov/vuln/detail/CVE-2025-43338) | ImageIO | Out-of-Bounds Access | Memory Corruption | 26 |
| [CVE-2025-43226](https://nvd.nist.gov/vuln/detail/CVE-2025-43226) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 17.7.9, 18.6 |
| [CVE-2025-31251](https://nvd.nist.gov/vuln/detail/CVE-2025-31251) | AppleJPEG | Input Validation Error | Memory Corruption | 17.7.7, 18.5 |
| [CVE-2025-31226](https://nvd.nist.gov/vuln/detail/CVE-2025-31226) | ImageIO | Logic Error | Crash or Denial of Service | 17.7.7, 18.5 |
| [CVE-2025-24210](https://nvd.nist.gov/vuln/detail/CVE-2025-24210) | ImageIO | Logic Error | Data Exposure | 17.7.6, 18.4 |
| [CVE-2025-24086](https://nvd.nist.gov/vuln/detail/CVE-2025-24086) | ImageIO | Memory Error | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2024-54500](https://nvd.nist.gov/vuln/detail/CVE-2024-54500) | ImageIO | Not Published | Memory Disclosure | 17.7.3, 18.2 |
| [CVE-2024-54499](https://nvd.nist.gov/vuln/detail/CVE-2024-54499) | ImageIO | Use After Free | Code Execution | 18.2 |
| [CVE-2024-44297](https://nvd.nist.gov/vuln/detail/CVE-2024-44297) | ImageIO | Out-of-Bounds Access | Crash or Denial of Service | 17.7.1, 18.1 |
| [CVE-2024-44215](https://nvd.nist.gov/vuln/detail/CVE-2024-44215) | ImageIO | Not Published | Memory Disclosure | 17.7.1, 18.1 |
| [CVE-2024-44176](https://nvd.nist.gov/vuln/detail/CVE-2024-44176) | ImageIO | Out-of-Bounds Access | Crash or Denial of Service | 17.7, 18 |
| [CVE-2024-40806](https://nvd.nist.gov/vuln/detail/CVE-2024-40806) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2024-40784](https://nvd.nist.gov/vuln/detail/CVE-2024-40784) | ImageIO | Integer Overflow | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2024-40777](https://nvd.nist.gov/vuln/detail/CVE-2024-40777) | ImageIO | Out-of-Bounds Access | Crash or Denial of Service | 17.6 |
| [CVE-2024-27880](https://nvd.nist.gov/vuln/detail/CVE-2024-27880) | ImageIO | Out-of-Bounds Read | Crash or Denial of Service | 17.7, 18 |
| [CVE-2024-27836](https://nvd.nist.gov/vuln/detail/CVE-2024-27836) | ImageIO | Not Published | Code Execution | 17.5 |
| [CVE-2024-23286](https://nvd.nist.gov/vuln/detail/CVE-2024-23286) | ImageIO | Buffer Overflow | Code Execution | 16.7.6, 17.4 |
| [CVE-2024-23257](https://nvd.nist.gov/vuln/detail/CVE-2024-23257) | ImageIO | Memory Error | Memory Disclosure | 16.7.6 |
| [CVE-2023-52356](https://nvd.nist.gov/vuln/detail/CVE-2023-52356) | ImageIO | Not Published | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2023-42899](https://nvd.nist.gov/vuln/detail/CVE-2023-42899) | ImageIO | Memory Error | Code Execution | 16.7.3, 17.2 |
| [CVE-2023-42898](https://nvd.nist.gov/vuln/detail/CVE-2023-42898) | ImageIO | Memory Error | Code Execution | 17.2 |
| [CVE-2023-42888](https://nvd.nist.gov/vuln/detail/CVE-2023-42888) | ImageIO | Not Published | Memory Disclosure | 16.7.5, 17.2 |
| [CVE-2023-42865](https://nvd.nist.gov/vuln/detail/CVE-2023-42865) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 16.4 |
| [CVE-2023-42862](https://nvd.nist.gov/vuln/detail/CVE-2023-42862) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 16.4 |
| [CVE-2023-42848](https://nvd.nist.gov/vuln/detail/CVE-2023-42848) | ImageIO | Out-of-Bounds Access | Memory Corruption | 16.7.2, 17.1 |
| [CVE-2023-40416](https://nvd.nist.gov/vuln/detail/CVE-2023-40416) | ImageIO | Memory Error | Memory Disclosure | 16.7.2, 17.1 |
| [CVE-2023-32384](https://nvd.nist.gov/vuln/detail/CVE-2023-32384) | ImageIO | Buffer Overflow | Code Execution | 15.7.6, 16.5 |
| [CVE-2023-32372](https://nvd.nist.gov/vuln/detail/CVE-2023-32372) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 16.5 |
| [CVE-2023-27946](https://nvd.nist.gov/vuln/detail/CVE-2023-27946) | ImageIO | Out-of-Bounds Read | Code Execution | 15.7.4 |
| [CVE-2023-27929](https://nvd.nist.gov/vuln/detail/CVE-2023-27929) | ImageIO | Out-of-Bounds Read | Memory Disclosure | 16.4 |
| [CVE-2023-23535](https://nvd.nist.gov/vuln/detail/CVE-2023-23535) | ImageIO | Memory Error | Memory Disclosure | 15.7.4, 16.4 |
| [CVE-2023-23519](https://nvd.nist.gov/vuln/detail/CVE-2023-23519) | ImageIO | Memory Error | Crash or Denial of Service | 16.3 |
| [CVE-2023-6277](https://nvd.nist.gov/vuln/detail/CVE-2023-6277) | ImageIO | Not Published | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2022-46693](https://nvd.nist.gov/vuln/detail/CVE-2022-46693) | ImageIO | Out-of-Bounds Write | Code Execution | 16.2 |
| [CVE-2022-42851](https://nvd.nist.gov/vuln/detail/CVE-2022-42851) | ImageIO | Memory Error | Data Exposure | 16.2 |
| [CVE-2022-32841](https://nvd.nist.gov/vuln/detail/CVE-2022-32841) | ImageIO | Memory Error | Memory Disclosure | 15.6 |
| [CVE-2022-32830](https://nvd.nist.gov/vuln/detail/CVE-2022-32830) | ImageIO | Out-of-Bounds Read | Data Exposure | 15.6 |
| [CVE-2022-32802](https://nvd.nist.gov/vuln/detail/CVE-2022-32802) | ImageIO | Logic Error | Code Execution | 15.6 |
| [CVE-2022-32785](https://nvd.nist.gov/vuln/detail/CVE-2022-32785) | ImageIO | Null Pointer Dereference | Crash or Denial of Service | 15.6 |
| [CVE-2022-26711](https://nvd.nist.gov/vuln/detail/CVE-2022-26711) | ImageIO | Integer Overflow | Code Execution | 15.5 |
| [CVE-2022-22612](https://nvd.nist.gov/vuln/detail/CVE-2022-22612) | ImageIO | Denial of Service | Memory Corruption | 15.4 |
| [CVE-2022-22611](https://nvd.nist.gov/vuln/detail/CVE-2022-22611) | ImageIO | Out-of-Bounds Read | Code Execution | 15.4 |
| [CVE-2022-3970](https://nvd.nist.gov/vuln/detail/CVE-2022-3970) | ImageIO | Memory Error | Crash or Denial of Service | 16.6 |
| [CVE-2022-1622](https://nvd.nist.gov/vuln/detail/CVE-2022-1622) | ImageIO | Denial of Service | Crash or Denial of Service | 16 |
| [CVE-2021-30939](https://nvd.nist.gov/vuln/detail/CVE-2021-30939) | ImageIO | Out-of-Bounds Read | Code Execution | 15.2 |

## WebKit

The browser engine that shows websites in Safari and other apps.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2023-43010](https://nvd.nist.gov/vuln/detail/CVE-2023-43010) † | Memory Error | Memory Corruption | 15.8.7, 16.7.15, 17.2 |
| ⚠️ [CVE-2023-42916](https://nvd.nist.gov/vuln/detail/CVE-2023-42916) | Out-of-Bounds Read | Data Exposure | 15.8.1, 16.7.3, 17.1.2 |
| ⚠️ [CVE-2021-30952](https://nvd.nist.gov/vuln/detail/CVE-2021-30952) † | Integer Overflow | Code Execution | 15.2 |
| [CVE-2026-145409](https://nvd.nist.gov/vuln/detail/CVE-2026-145409) † | Use After Free | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-132514](https://nvd.nist.gov/vuln/detail/CVE-2026-132514) | Type Confusion | Crash or Denial of Service | 27.3 |
| [CVE-2026-132415](https://nvd.nist.gov/vuln/detail/CVE-2026-132415) † | Use After Free | Memory Corruption | 27.3 |
| [CVE-2026-132408](https://nvd.nist.gov/vuln/detail/CVE-2026-132408) | Use After Free | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-113904](https://nvd.nist.gov/vuln/detail/CVE-2026-113904) | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112693](https://nvd.nist.gov/vuln/detail/CVE-2026-112693) | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112684](https://nvd.nist.gov/vuln/detail/CVE-2026-112684) | Not Published | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112654](https://nvd.nist.gov/vuln/detail/CVE-2026-112654) | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112626](https://nvd.nist.gov/vuln/detail/CVE-2026-112626) † | Use After Free | Code Execution | 26.7.2, 27.2 |
| [CVE-2026-112599](https://nvd.nist.gov/vuln/detail/CVE-2026-112599) | Use After Free | Crash or Denial of Service | 27.2 |
| [CVE-2026-65351](https://nvd.nist.gov/vuln/detail/CVE-2026-65351) | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-64781](https://nvd.nist.gov/vuln/detail/CVE-2026-64781) | Input Validation Error | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-64730](https://nvd.nist.gov/vuln/detail/CVE-2026-64730) | User Interface Error | Spoofing | 26.6 |
| [CVE-2026-43795](https://nvd.nist.gov/vuln/detail/CVE-2026-43795) | Memory Error | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-43735](https://nvd.nist.gov/vuln/detail/CVE-2026-43735) | Not Published | Cross-Site Access or Script Injection | 18.7.10, 26.5.2 |
| [CVE-2026-43707](https://nvd.nist.gov/vuln/detail/CVE-2026-43707) | Memory Error | Crash or Denial of Service | 26.5.2 |
| [CVE-2026-43699](https://nvd.nist.gov/vuln/detail/CVE-2026-43699) | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2026-43676](https://nvd.nist.gov/vuln/detail/CVE-2026-43676) | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2026-28955](https://nvd.nist.gov/vuln/detail/CVE-2026-28955) | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28883](https://nvd.nist.gov/vuln/detail/CVE-2026-28883) | Use After Free | Crash or Denial of Service | 26.5 |
| [CVE-2026-20652](https://nvd.nist.gov/vuln/detail/CVE-2026-20652) | Memory Error | Crash or Denial of Service | 18.7.5, 26.3 |
| [CVE-2026-20636](https://nvd.nist.gov/vuln/detail/CVE-2026-20636) | Memory Error | Crash or Denial of Service | 26.3 |
| [CVE-2026-20635](https://nvd.nist.gov/vuln/detail/CVE-2026-20635) | Memory Error | Crash or Denial of Service | 18.7.5, 26.3 |
| [CVE-2025-46299](https://nvd.nist.gov/vuln/detail/CVE-2025-46299) | Uninitialized Memory | Memory Disclosure | 26.2 |
| [CVE-2025-43531](https://nvd.nist.gov/vuln/detail/CVE-2025-43531) | Race Condition | Crash or Denial of Service | 18.7.3, 26.2 |
| [CVE-2025-43501](https://nvd.nist.gov/vuln/detail/CVE-2025-43501) | Buffer Overflow | Crash or Denial of Service | 18.7.3, 26.2 |
| [CVE-2025-43458](https://nvd.nist.gov/vuln/detail/CVE-2025-43458) | Not Published | Crash or Denial of Service | 18.7.2, 26.1 |
| [CVE-2025-43443](https://nvd.nist.gov/vuln/detail/CVE-2025-43443) | Not Published | Crash or Denial of Service | 18.7.2, 26.1 |
| [CVE-2025-43433](https://nvd.nist.gov/vuln/detail/CVE-2025-43433) † | Memory Error | Memory Corruption | 18.7.2, 26.1 |
| [CVE-2025-31238](https://nvd.nist.gov/vuln/detail/CVE-2025-31238) | Not Published | Memory Corruption | 18.5 |
| [CVE-2025-24223](https://nvd.nist.gov/vuln/detail/CVE-2025-24223) † | Memory Error | Memory Corruption | 18.5 |
| [CVE-2025-24213](https://nvd.nist.gov/vuln/detail/CVE-2025-24213) † | Type Confusion | Memory Corruption | 17.7.7, 18.5 |
| [CVE-2024-54658](https://nvd.nist.gov/vuln/detail/CVE-2024-54658) | Memory Error | Crash or Denial of Service | 17.4 |
| [CVE-2024-40789](https://nvd.nist.gov/vuln/detail/CVE-2024-40789) | Out-of-Bounds Access | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2023-42950](https://nvd.nist.gov/vuln/detail/CVE-2023-42950) † | Use After Free | Code Execution | 17.2 |
| [CVE-2023-42866](https://nvd.nist.gov/vuln/detail/CVE-2023-42866) † | Memory Error | Code Execution | 16.6 |
| [CVE-2023-41976](https://nvd.nist.gov/vuln/detail/CVE-2023-41976) | Use After Free | Code Execution | 16.7.2, 17.1 |
| [CVE-2023-40447](https://nvd.nist.gov/vuln/detail/CVE-2023-40447) | Memory Error | Code Execution | 16.7.2, 17.1 |
| [CVE-2023-32393](https://nvd.nist.gov/vuln/detail/CVE-2023-32393) † | Memory Error | Code Execution | 16.3 |
| [CVE-2022-46699](https://nvd.nist.gov/vuln/detail/CVE-2022-46699) † | Memory Error | Code Execution | 16.2 |
| [CVE-2022-46698](https://nvd.nist.gov/vuln/detail/CVE-2022-46698) | Logic Error | Data Exposure | 16.2 |
| [CVE-2022-46696](https://nvd.nist.gov/vuln/detail/CVE-2022-46696) † | Memory Error | Code Execution | 16.2 |
| [CVE-2022-46691](https://nvd.nist.gov/vuln/detail/CVE-2022-46691) † | Denial of Service | Code Execution | 15.7.2, 16.2 |
| [CVE-2022-42867](https://nvd.nist.gov/vuln/detail/CVE-2022-42867) † | Use After Free | Code Execution | 16.2 |
| [CVE-2022-42852](https://nvd.nist.gov/vuln/detail/CVE-2022-42852) | Memory Error | Memory Disclosure | 15.7.2, 16.2 |
| [CVE-2022-42826](https://nvd.nist.gov/vuln/detail/CVE-2022-42826) † | Use After Free | Code Execution | 16.1 |
| [CVE-2022-32888](https://nvd.nist.gov/vuln/detail/CVE-2022-32888) † | Out-of-Bounds Write | Code Execution | 15.7, 16 |
| [CVE-2022-32885](https://nvd.nist.gov/vuln/detail/CVE-2022-32885) † | Memory Error | Code Execution | 15.6 |
| [CVE-2022-32863](https://nvd.nist.gov/vuln/detail/CVE-2022-32863) † | Memory Error | Code Execution | 15.6 |
| [CVE-2022-22624](https://nvd.nist.gov/vuln/detail/CVE-2022-22624) † | Use After Free | Code Execution | 15.4 |
| [CVE-2022-22590](https://nvd.nist.gov/vuln/detail/CVE-2022-22590) † | Use After Free | Code Execution | 15.3 |
| [CVE-2022-22589](https://nvd.nist.gov/vuln/detail/CVE-2022-22589) | Input Validation Error | Cross-Site Access or Script Injection | 15.3 |
| [CVE-2021-30984](https://nvd.nist.gov/vuln/detail/CVE-2021-30984) † | Race Condition | Code Execution | 15.2 |
| [CVE-2021-30954](https://nvd.nist.gov/vuln/detail/CVE-2021-30954) † | Type Confusion | Code Execution | 15.2 |
| [CVE-2021-30953](https://nvd.nist.gov/vuln/detail/CVE-2021-30953) † | Out-of-Bounds Read | Code Execution | 15.2 |
| [CVE-2021-30951](https://nvd.nist.gov/vuln/detail/CVE-2021-30951) † | Use After Free | Code Execution | 15.2 |
| [CVE-2021-30936](https://nvd.nist.gov/vuln/detail/CVE-2021-30936) † | Use After Free | Code Execution | 15.2 |
| [CVE-2021-30934](https://nvd.nist.gov/vuln/detail/CVE-2021-30934) † | Buffer Overflow | Code Execution | 15.2 |
| [CVE-2021-30889](https://nvd.nist.gov/vuln/detail/CVE-2021-30889) † | Buffer Overflow | Code Execution | 15.1 |

## Model I/O

Opens 3D model files, for example in the USD format.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145430](https://nvd.nist.gov/vuln/detail/CVE-2026-145430) † | Out-of-Bounds Read | Crash or Denial of Service | 27.3 |
| [CVE-2026-132553](https://nvd.nist.gov/vuln/detail/CVE-2026-132553) | Integer Overflow | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132552](https://nvd.nist.gov/vuln/detail/CVE-2026-132552) † | Out-of-Bounds Write | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132551](https://nvd.nist.gov/vuln/detail/CVE-2026-132551) | Memory Error | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132436](https://nvd.nist.gov/vuln/detail/CVE-2026-132436) † | Out-of-Bounds Write | Code Execution | 26.7.4, 27.3 |
| [CVE-2026-132330](https://nvd.nist.gov/vuln/detail/CVE-2026-132330) † | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132323](https://nvd.nist.gov/vuln/detail/CVE-2026-132323) † | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-132314](https://nvd.nist.gov/vuln/detail/CVE-2026-132314) † | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-132313](https://nvd.nist.gov/vuln/detail/CVE-2026-132313) † | Integer Overflow | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113999](https://nvd.nist.gov/vuln/detail/CVE-2026-113999) † | Out-of-Bounds Write | Crash or Denial of Service | 27.3 |
| [CVE-2026-113959](https://nvd.nist.gov/vuln/detail/CVE-2026-113959) † | Out-of-Bounds Write | Memory Corruption | 27.3 |
| [CVE-2026-113953](https://nvd.nist.gov/vuln/detail/CVE-2026-113953) † | Integer Overflow | Crash or Denial of Service | 27.2 |
| [CVE-2026-113893](https://nvd.nist.gov/vuln/detail/CVE-2026-113893) † | Out-of-Bounds Write | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-112565](https://nvd.nist.gov/vuln/detail/CVE-2026-112565) † | Integer Overflow | Memory Corruption | 26.7, 27.2 |
| [CVE-2026-112486](https://nvd.nist.gov/vuln/detail/CVE-2026-112486) † | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112485](https://nvd.nist.gov/vuln/detail/CVE-2026-112485) † | Memory Error | Memory Corruption | 27.2 |
| [CVE-2026-112461](https://nvd.nist.gov/vuln/detail/CVE-2026-112461) † | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112449](https://nvd.nist.gov/vuln/detail/CVE-2026-112449) † | Integer Overflow | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112413](https://nvd.nist.gov/vuln/detail/CVE-2026-112413) † | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-84497](https://nvd.nist.gov/vuln/detail/CVE-2026-84497) † | Buffer Overflow | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-64774](https://nvd.nist.gov/vuln/detail/CVE-2026-64774) | Integer Overflow | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-64772](https://nvd.nist.gov/vuln/detail/CVE-2026-64772) | Out-of-Bounds Write | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-64771](https://nvd.nist.gov/vuln/detail/CVE-2026-64771) | Buffer Overflow | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-64770](https://nvd.nist.gov/vuln/detail/CVE-2026-64770) | Out-of-Bounds Write | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-64769](https://nvd.nist.gov/vuln/detail/CVE-2026-64769) | Out-of-Bounds Write | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-64768](https://nvd.nist.gov/vuln/detail/CVE-2026-64768) | Out-of-Bounds Read | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-64722](https://nvd.nist.gov/vuln/detail/CVE-2026-64722) † | Buffer Overflow | Memory Disclosure | 18.7.10, 26.6 |
| [CVE-2026-43733](https://nvd.nist.gov/vuln/detail/CVE-2026-43733) † | Memory Error | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-43729](https://nvd.nist.gov/vuln/detail/CVE-2026-43729) † | Memory Error | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-28941](https://nvd.nist.gov/vuln/detail/CVE-2026-28941) † | Not Published | Memory Disclosure | 18.7.9 |
| [CVE-2026-28940](https://nvd.nist.gov/vuln/detail/CVE-2026-28940) † | Memory Error | Memory Corruption | 18.7.9, 26.5 |
| [CVE-2026-20616](https://nvd.nist.gov/vuln/detail/CVE-2026-20616) | Out-of-Bounds Write | Crash or Denial of Service | 18.7.5 |
| [CVE-2025-43386](https://nvd.nist.gov/vuln/detail/CVE-2025-43386) † | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 |
| [CVE-2025-43385](https://nvd.nist.gov/vuln/detail/CVE-2025-43385) † | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 |
| [CVE-2025-43384](https://nvd.nist.gov/vuln/detail/CVE-2025-43384) † | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 |
| [CVE-2025-43383](https://nvd.nist.gov/vuln/detail/CVE-2025-43383) † | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 |
| [CVE-2025-43377](https://nvd.nist.gov/vuln/detail/CVE-2025-43377) | Out-of-Bounds Read | Crash or Denial of Service | 18.7.2 |
| [CVE-2025-43224](https://nvd.nist.gov/vuln/detail/CVE-2025-43224) † | Out-of-Bounds Access | Memory Corruption | 18.6 |
| [CVE-2025-43221](https://nvd.nist.gov/vuln/detail/CVE-2025-43221) † | Out-of-Bounds Access | Memory Corruption | 18.6 |
| [CVE-2025-31281](https://nvd.nist.gov/vuln/detail/CVE-2025-31281) † | Input Validation Error | Crash or Denial of Service | 18.6 |
| [CVE-2023-32368](https://nvd.nist.gov/vuln/detail/CVE-2023-32368) † | Out-of-Bounds Read | Memory Disclosure | 16.5 |
| [CVE-2023-27950](https://nvd.nist.gov/vuln/detail/CVE-2023-27950) | Out-of-Bounds Read | Memory Disclosure | 15.7.4 |
| [CVE-2023-27949](https://nvd.nist.gov/vuln/detail/CVE-2023-27949) † | Out-of-Bounds Read | Code Execution | 15.7.4 |
| [CVE-2023-5841](https://nvd.nist.gov/vuln/detail/CVE-2023-5841) | Not Published | Crash or Denial of Service | 18 |
| [CVE-2022-42810](https://nvd.nist.gov/vuln/detail/CVE-2022-42810) † | Memory Error | Memory Disclosure | 15.7.1, 16.1 |
| [CVE-2022-22579](https://nvd.nist.gov/vuln/detail/CVE-2022-22579) | Unprotected Data | Code Execution | 15.3 |
| [CVE-2021-31009](https://nvd.nist.gov/vuln/detail/CVE-2021-31009) | Not Published | Other | 15.2 |
| [CVE-2021-30979](https://nvd.nist.gov/vuln/detail/CVE-2021-30979) † | Buffer Overflow | Code Execution | 15.2 |
| [CVE-2021-30973](https://nvd.nist.gov/vuln/detail/CVE-2021-30973) † | Out-of-Bounds Read | Data Exposure | 15.2 |
| [CVE-2021-30971](https://nvd.nist.gov/vuln/detail/CVE-2021-30971) † | Out-of-Bounds Write | Code Execution | 15.2 |
| [CVE-2021-30941](https://nvd.nist.gov/vuln/detail/CVE-2021-30941) † | Buffer Overflow | Memory Disclosure | 15.2 |
| [CVE-2021-30940](https://nvd.nist.gov/vuln/detail/CVE-2021-30940) † | Buffer Overflow | Memory Disclosure | 15.2 |
| [CVE-2021-30929](https://nvd.nist.gov/vuln/detail/CVE-2021-30929) † | Out-of-Bounds Write | Memory Disclosure | 15.2 |
| [CVE-2021-30911](https://nvd.nist.gov/vuln/detail/CVE-2021-30911) † | Out-of-Bounds Read | Memory Disclosure | 15.1 |
| [CVE-2021-30910](https://nvd.nist.gov/vuln/detail/CVE-2021-30910) | Out-of-Bounds Read | Data Exposure | 15.1 |

## Audio, CoreAudio, Media Session, MediaExperience

Plays, records and processes sound.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2025-31200](https://nvd.nist.gov/vuln/detail/CVE-2025-31200) | CoreAudio | Out-of-Bounds Access | Code Execution | 18.4.1 |
| [CVE-2026-145427](https://nvd.nist.gov/vuln/detail/CVE-2026-145427) | Audio | Out-of-Bounds Write | Memory Corruption | 27.3 |
| [CVE-2026-132438](https://nvd.nist.gov/vuln/detail/CVE-2026-132438) | CoreAudio | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-132423](https://nvd.nist.gov/vuln/detail/CVE-2026-132423) | CoreAudio | Integer Overflow | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-132350](https://nvd.nist.gov/vuln/detail/CVE-2026-132350) | Audio | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-132349](https://nvd.nist.gov/vuln/detail/CVE-2026-132349) | Audio | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-113920](https://nvd.nist.gov/vuln/detail/CVE-2026-113920) | CoreAudio | Memory Error | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113912](https://nvd.nist.gov/vuln/detail/CVE-2026-113912) | CoreAudio | Out-of-Bounds Access | Memory Corruption | 26.7, 27.2 |
| [CVE-2026-113907](https://nvd.nist.gov/vuln/detail/CVE-2026-113907) | CoreAudio | Buffer Overflow | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112638](https://nvd.nist.gov/vuln/detail/CVE-2026-112638) | CoreAudio | Buffer Overflow | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112546](https://nvd.nist.gov/vuln/detail/CVE-2026-112546) | Audio | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112528](https://nvd.nist.gov/vuln/detail/CVE-2026-112528) | Audio | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112527](https://nvd.nist.gov/vuln/detail/CVE-2026-112527) | Audio | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112422](https://nvd.nist.gov/vuln/detail/CVE-2026-112422) | Audio | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-86972](https://nvd.nist.gov/vuln/detail/CVE-2026-86972) | CoreAudio | Buffer Overflow | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-86969](https://nvd.nist.gov/vuln/detail/CVE-2026-86969) | CoreAudio | Out-of-Bounds Write | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-65386](https://nvd.nist.gov/vuln/detail/CVE-2026-65386) | Audio | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-65339](https://nvd.nist.gov/vuln/detail/CVE-2026-65339) | Audio | Logic Error | Data Exposure | 18.7.11, 26.6.1 |
| [CVE-2026-64725](https://nvd.nist.gov/vuln/detail/CVE-2026-64725) | Audio | Out-of-Bounds Write | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43803](https://nvd.nist.gov/vuln/detail/CVE-2026-43803) | CoreAudio | Out-of-Bounds Write | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43744](https://nvd.nist.gov/vuln/detail/CVE-2026-43744) | CoreAudio | Out-of-Bounds Write | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43673](https://nvd.nist.gov/vuln/detail/CVE-2026-43673) | CoreAudio | Memory Error | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-39869](https://nvd.nist.gov/vuln/detail/CVE-2026-39869) | Audio | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28879](https://nvd.nist.gov/vuln/detail/CVE-2026-28879) | Audio | Use After Free | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2026-28822](https://nvd.nist.gov/vuln/detail/CVE-2026-28822) | Audio | Type Confusion | Crash or Denial of Service | 26.4 |
| [CVE-2026-20611](https://nvd.nist.gov/vuln/detail/CVE-2026-20611) | CoreAudio | Out-of-Bounds Access | Memory Corruption | 18.7.5, 26.3 |
| [CVE-2025-43475](https://nvd.nist.gov/vuln/detail/CVE-2025-43475) | MediaExperience | Unprotected Data | Data Exposure | 26.2 |
| [CVE-2025-43423](https://nvd.nist.gov/vuln/detail/CVE-2025-43423) | Audio | Unprotected Data | Lock Screen or Physical Access | 18.7.2, 26.1 |
| [CVE-2025-43361](https://nvd.nist.gov/vuln/detail/CVE-2025-43361) | Audio | Out-of-Bounds Read | Kernel Memory Access | 26 |
| [CVE-2025-43349](https://nvd.nist.gov/vuln/detail/CVE-2025-43349) | CoreAudio | Out-of-Bounds Write | Crash or Denial of Service | 18.7, 26 |
| [CVE-2025-43346](https://nvd.nist.gov/vuln/detail/CVE-2025-43346) | Audio | Out-of-Bounds Access | Memory Corruption | 18.7, 26 |
| [CVE-2025-43277](https://nvd.nist.gov/vuln/detail/CVE-2025-43277) | CoreAudio | Memory Error | Memory Corruption | 18.6 |
| [CVE-2025-43205](https://nvd.nist.gov/vuln/detail/CVE-2025-43205) | Audio | Out-of-Bounds Access | Security Check Bypass | 17.7.6, 18.4 |
| [CVE-2025-31235](https://nvd.nist.gov/vuln/detail/CVE-2025-31235) | Audio | Double Free | Crash or Denial of Service | 17.7.7 |
| [CVE-2025-31208](https://nvd.nist.gov/vuln/detail/CVE-2025-31208) | CoreAudio | Not Published | Crash or Denial of Service | 17.7.7, 18.5 |
| [CVE-2025-24244](https://nvd.nist.gov/vuln/detail/CVE-2025-24244) | Audio | Memory Error | Memory Disclosure | 17.7.6, 18.4 |
| [CVE-2025-24243](https://nvd.nist.gov/vuln/detail/CVE-2025-24243) | Audio | Memory Error | Code Execution | 17.7.6, 18.4 |
| [CVE-2025-24230](https://nvd.nist.gov/vuln/detail/CVE-2025-24230) | CoreAudio | Out-of-Bounds Read | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2025-24163](https://nvd.nist.gov/vuln/detail/CVE-2025-24163) | CoreAudio | Not Published | Crash or Denial of Service | 17.7.4, 18.4 |
| [CVE-2025-24161](https://nvd.nist.gov/vuln/detail/CVE-2025-24161) | CoreAudio | Not Published | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2025-24160](https://nvd.nist.gov/vuln/detail/CVE-2025-24160) | CoreAudio | Not Published | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2024-54503](https://nvd.nist.gov/vuln/detail/CVE-2024-54503) | Audio | User Interface Error | Camera, Microphone or Input Capture | 18.2 |
| [CVE-2024-44207](https://nvd.nist.gov/vuln/detail/CVE-2024-44207) | Media Session | Not Published | Camera, Microphone or Input Capture | 18.0.1 |
| [CVE-2022-42798](https://nvd.nist.gov/vuln/detail/CVE-2022-42798) | Audio | Memory Error | Data Exposure | 15.7.1, 16.1 |
| [CVE-2022-42796](https://nvd.nist.gov/vuln/detail/CVE-2022-42796) | Audio | Not Published | Privilege Escalation | 15.7 |
| [CVE-2022-32825](https://nvd.nist.gov/vuln/detail/CVE-2022-32825) | Audio | Memory Error | Kernel Memory Access | 15.6 |
| [CVE-2022-32820](https://nvd.nist.gov/vuln/detail/CVE-2022-32820) | Audio | Out-of-Bounds Write | Kernel Code Execution | 15.6 |
| [CVE-2021-30960](https://nvd.nist.gov/vuln/detail/CVE-2021-30960) | Audio | Buffer Overflow | Data Exposure | 15.2 |
| [CVE-2021-30958](https://nvd.nist.gov/vuln/detail/CVE-2021-30958) | CoreAudio | Out-of-Bounds Read | Code Execution | 15.2 |
| [CVE-2021-30957](https://nvd.nist.gov/vuln/detail/CVE-2021-30957) | CoreAudio | Buffer Overflow | Code Execution | 15.2 |
| [CVE-2021-30907](https://nvd.nist.gov/vuln/detail/CVE-2021-30907) | Audio | Integer Overflow | Privilege Escalation | 15.1 |
| [CVE-2021-30905](https://nvd.nist.gov/vuln/detail/CVE-2021-30905) | CoreAudio | Out-of-Bounds Read | Data Exposure | 15.1 |

## Apple Neural Engine

Runs machine learning on a special chip, for example to recognize objects in photos.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132465](https://nvd.nist.gov/vuln/detail/CVE-2026-132465) | Out-of-Bounds Write | Crash or Denial of Service | 27.3 |
| [CVE-2026-113923](https://nvd.nist.gov/vuln/detail/CVE-2026-113923) | Out-of-Bounds Write | Kernel Memory Access | 27.3 |
| [CVE-2026-112696](https://nvd.nist.gov/vuln/detail/CVE-2026-112696) | Out-of-Bounds Write | Kernel Memory Access | 27.2 |
| [CVE-2026-84634](https://nvd.nist.gov/vuln/detail/CVE-2026-84634) | Race Condition | Kernel Memory Access | 27 |
| [CVE-2026-84595](https://nvd.nist.gov/vuln/detail/CVE-2026-84595) | Out-of-Bounds Write | Crash or Denial of Service | 27 |
| [CVE-2026-84494](https://nvd.nist.gov/vuln/detail/CVE-2026-84494) | Out-of-Bounds Write | Kernel Memory Access | 27.2 |
| [CVE-2026-65408](https://nvd.nist.gov/vuln/detail/CVE-2026-65408) | Integer Overflow | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-43748](https://nvd.nist.gov/vuln/detail/CVE-2026-43748) | Out-of-Bounds Write | Crash or Denial of Service | 26.6 |
| [CVE-2026-28928](https://nvd.nist.gov/vuln/detail/CVE-2026-28928) | Use After Free | Crash or Denial of Service | 26.6 |
| [CVE-2025-43462](https://nvd.nist.gov/vuln/detail/CVE-2025-43462) | Memory Error | Kernel Memory Access | 26.1 |
| [CVE-2025-43447](https://nvd.nist.gov/vuln/detail/CVE-2025-43447) | Memory Error | Kernel Memory Access | 26.1 |
| [CVE-2025-43344](https://nvd.nist.gov/vuln/detail/CVE-2025-43344) | Out-of-Bounds Access | Crash or Denial of Service | 26 |
| [CVE-2024-27826](https://nvd.nist.gov/vuln/detail/CVE-2024-27826) | Memory Error | Crash or Denial of Service | 17.5 |
| [CVE-2024-23212](https://nvd.nist.gov/vuln/detail/CVE-2024-23212) | Memory Error | Kernel Code Execution | 16.7.5, 17.3 |
| [CVE-2023-42969](https://nvd.nist.gov/vuln/detail/CVE-2023-42969) | Cache Error | Sandbox Escape | 16.7, 17 |
| [CVE-2023-42871](https://nvd.nist.gov/vuln/detail/CVE-2023-42871) | Memory Error | Kernel Code Execution | 17 |
| [CVE-2023-41174](https://nvd.nist.gov/vuln/detail/CVE-2023-41174) | Memory Error | Kernel Code Execution | 17 |
| [CVE-2023-41071](https://nvd.nist.gov/vuln/detail/CVE-2023-41071) | Use After Free | Kernel Code Execution | 17 |
| [CVE-2023-40432](https://nvd.nist.gov/vuln/detail/CVE-2023-40432) | Memory Error | Kernel Code Execution | 17 |
| [CVE-2023-40412](https://nvd.nist.gov/vuln/detail/CVE-2023-40412) | Memory Error | Kernel Code Execution | 17 |
| [CVE-2023-40410](https://nvd.nist.gov/vuln/detail/CVE-2023-40410) | Out-of-Bounds Read | Kernel Memory Access | 17 |
| [CVE-2023-40409](https://nvd.nist.gov/vuln/detail/CVE-2023-40409) | Memory Error | Kernel Code Execution | 17 |
| [CVE-2023-40399](https://nvd.nist.gov/vuln/detail/CVE-2023-40399) | Memory Error | Kernel Memory Access | 17 |
| [CVE-2023-38580](https://nvd.nist.gov/vuln/detail/CVE-2023-38580) | Memory Error | Kernel Code Execution | 16.6 |
| [CVE-2023-38136](https://nvd.nist.gov/vuln/detail/CVE-2023-38136) | Memory Error | Kernel Code Execution | 16.6 |
| [CVE-2023-34425](https://nvd.nist.gov/vuln/detail/CVE-2023-34425) | Memory Error | Kernel Code Execution | 15.7.8, 16.6 |
| [CVE-2023-32425](https://nvd.nist.gov/vuln/detail/CVE-2023-32425) | Memory Error | Privilege Escalation | 15.7.6, 16.5 |
| [CVE-2023-27970](https://nvd.nist.gov/vuln/detail/CVE-2023-27970) | Out-of-Bounds Write | Kernel Code Execution | 16.4 |
| [CVE-2023-27959](https://nvd.nist.gov/vuln/detail/CVE-2023-27959) | Memory Error | Kernel Code Execution | 16.4 |
| [CVE-2023-23540](https://nvd.nist.gov/vuln/detail/CVE-2023-23540) | Memory Error | Kernel Code Execution | 15.7.8, 16.4 |
| [CVE-2023-23532](https://nvd.nist.gov/vuln/detail/CVE-2023-23532) | Not Published | Sandbox Escape | 15.7.6, 16.4 |
| [CVE-2022-42805](https://nvd.nist.gov/vuln/detail/CVE-2022-42805) | Integer Overflow | Kernel Code Execution | 15.6 |
| [CVE-2022-32948](https://nvd.nist.gov/vuln/detail/CVE-2022-32948) | Out-of-Bounds Read | Kernel Code Execution | 15.6 |
| [CVE-2022-32932](https://nvd.nist.gov/vuln/detail/CVE-2022-32932) | Memory Error | Kernel Code Execution | 15.7.1, 16.1 |
| [CVE-2022-32899](https://nvd.nist.gov/vuln/detail/CVE-2022-32899) | Memory Error | Kernel Code Execution | 15.7, 16 |
| [CVE-2022-32898](https://nvd.nist.gov/vuln/detail/CVE-2022-32898) | Memory Error | Kernel Code Execution | 15.7, 16 |
| [CVE-2022-32889](https://nvd.nist.gov/vuln/detail/CVE-2022-32889) | Memory Error | Kernel Code Execution | 16 |
| [CVE-2022-32858](https://nvd.nist.gov/vuln/detail/CVE-2022-32858) | Memory Error | Kernel Memory Access | 16 |
| [CVE-2022-32845](https://nvd.nist.gov/vuln/detail/CVE-2022-32845) | Out-of-Bounds Read | Kernel Code Execution | 15.6 |
| [CVE-2022-32840](https://nvd.nist.gov/vuln/detail/CVE-2022-32840) | Not Published | Kernel Code Execution | 15.6 |
| [CVE-2022-32829](https://nvd.nist.gov/vuln/detail/CVE-2022-32829) | Not Published | Kernel Code Execution | 15.6 |
| [CVE-2022-32810](https://nvd.nist.gov/vuln/detail/CVE-2022-32810) | Memory Error | Kernel Code Execution | 15.6 |

## Shortcuts, App Intents, Intents

Runs actions from apps automatically, by voice or with a tap.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132450](https://nvd.nist.gov/vuln/detail/CVE-2026-132450) | Shortcuts | Permission Error | Data Exposure | 27.3 |
| [CVE-2026-113963](https://nvd.nist.gov/vuln/detail/CVE-2026-113963) | App Intents | Permission Error | Data Exposure | 27.2.1 |
| [CVE-2026-112692](https://nvd.nist.gov/vuln/detail/CVE-2026-112692) | App Intents | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-112559](https://nvd.nist.gov/vuln/detail/CVE-2026-112559) | Shortcuts | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112455](https://nvd.nist.gov/vuln/detail/CVE-2026-112455) | Shortcuts | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-84600](https://nvd.nist.gov/vuln/detail/CVE-2026-84600) | Shortcuts | Permission Error | Unauthorized Action | 27 |
| [CVE-2026-84582](https://nvd.nist.gov/vuln/detail/CVE-2026-84582) | App Intents | Unprotected Data | Data Exposure | 27 |
| [CVE-2026-28995](https://nvd.nist.gov/vuln/detail/CVE-2026-28995) | App Intents | Logic Error | Sandbox Escape | 18.7.9, 26.5 |
| [CVE-2026-28993](https://nvd.nist.gov/vuln/detail/CVE-2026-28993) | Shortcuts | Permission Error | Data Exposure | 18.7.9, 26.5 |
| [CVE-2026-20653](https://nvd.nist.gov/vuln/detail/CVE-2026-20653) | Shortcuts | File or Path Error | Data Exposure | 18.7.5, 26.3 |
| [CVE-2025-43499](https://nvd.nist.gov/vuln/detail/CVE-2025-43499) | Shortcuts | Permission Error | Data Exposure | 18.7.2 |
| [CVE-2025-43358](https://nvd.nist.gov/vuln/detail/CVE-2025-43358) | Shortcuts | Permission Error | Sandbox Escape | 18.7, 26 |
| [CVE-2025-30465](https://nvd.nist.gov/vuln/detail/CVE-2025-30465) | Shortcuts | Permission Error | File Access | 17.7.6 |
| [CVE-2025-30433](https://nvd.nist.gov/vuln/detail/CVE-2025-30433) | Shortcuts | Permission Error | File Access | 17.7.6, 18.4 |
| [CVE-2024-44269](https://nvd.nist.gov/vuln/detail/CVE-2024-44269) | Shortcuts | Logic Error | File Access | 17.7.1, 18.1 |
| [CVE-2024-44254](https://nvd.nist.gov/vuln/detail/CVE-2024-44254) | Shortcuts | Unprotected Data | Data Exposure | 18.1 |
| [CVE-2024-44158](https://nvd.nist.gov/vuln/detail/CVE-2024-44158) | Shortcuts | Unprotected Data | Data Exposure | 17.7 |
| [CVE-2024-40844](https://nvd.nist.gov/vuln/detail/CVE-2024-40844) | Shortcuts | Unprotected Data | Data Exposure | 17.7 |
| [CVE-2024-40836](https://nvd.nist.gov/vuln/detail/CVE-2024-40836) | Shortcuts | Logic Error | Data Exposure | 16.7.9, 17.6 |
| [CVE-2024-40835](https://nvd.nist.gov/vuln/detail/CVE-2024-40835) | Shortcuts | Logic Error | Data Exposure | 16.7.9, 17.6 |
| [CVE-2024-40833](https://nvd.nist.gov/vuln/detail/CVE-2024-40833) | Shortcuts | Logic Error | Data Exposure | 16.7.9 |
| [CVE-2024-40812](https://nvd.nist.gov/vuln/detail/CVE-2024-40812) | Shortcuts | Logic Error | Security Check Bypass | 16.7.9, 17.6 |
| [CVE-2024-40809](https://nvd.nist.gov/vuln/detail/CVE-2024-40809) | Shortcuts | Logic Error | Security Check Bypass | 16.7.9, 17.6 |
| [CVE-2024-40793](https://nvd.nist.gov/vuln/detail/CVE-2024-40793) | Shortcuts | Not Published | Data Exposure | 16.7.9, 17.6 |
| [CVE-2024-40787](https://nvd.nist.gov/vuln/detail/CVE-2024-40787) | Shortcuts | Permission Error | Security Check Bypass | 17.6 |
| [CVE-2024-27855](https://nvd.nist.gov/vuln/detail/CVE-2024-27855) | Shortcuts | Not Published | Data Exposure | 16.7.8, 17.5 |
| [CVE-2024-27821](https://nvd.nist.gov/vuln/detail/CVE-2024-27821) | Shortcuts | File or Path Error | Data Exposure | 17.5 |
| [CVE-2024-23292](https://nvd.nist.gov/vuln/detail/CVE-2024-23292) | Shortcuts | Unprotected Data | Data Exposure | 17.4 |
| [CVE-2024-23217](https://nvd.nist.gov/vuln/detail/CVE-2024-23217) | Shortcuts | Unprotected Data | Privacy Permission Bypass | 17.3 |
| [CVE-2024-23204](https://nvd.nist.gov/vuln/detail/CVE-2024-23204) | Shortcuts | Permission Error | Data Exposure | 16.7.6, 17.3 |
| [CVE-2024-23203](https://nvd.nist.gov/vuln/detail/CVE-2024-23203) | Shortcuts | Permission Error | Data Exposure | 16.7.6, 17.3 |
| [CVE-2023-42961](https://nvd.nist.gov/vuln/detail/CVE-2023-42961) | Intents | File or Path Error | Sandbox Escape | 16.7, 17 |
| [CVE-2023-32404](https://nvd.nist.gov/vuln/detail/CVE-2023-32404) | Shortcuts | Permission Error | Privacy Permission Bypass | 16.5 |
| [CVE-2023-32391](https://nvd.nist.gov/vuln/detail/CVE-2023-32391) | Shortcuts | Not Published | Data Exposure | 15.7.6, 16.5 |
| [CVE-2023-27963](https://nvd.nist.gov/vuln/detail/CVE-2023-27963) | Shortcuts | Permission Error | Data Exposure | 15.7.4, 16.4 |
| [CVE-2022-32938](https://nvd.nist.gov/vuln/detail/CVE-2022-32938) | Shortcuts | File or Path Error | File Access | 16.1 |
| [CVE-2022-32872](https://nvd.nist.gov/vuln/detail/CVE-2022-32872) | Shortcuts | Logic Error | Lock Screen or Physical Access | 15.7, 16 |
| [CVE-2022-26703](https://nvd.nist.gov/vuln/detail/CVE-2022-26703) | Shortcuts | Permission Error | Lock Screen or Physical Access | 15.5 |

## CoreMedia, CoreMedia Playback, CoreMedia Video Toolbox, CoreVideo

Handles video and sound for playback and recording in apps.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2025-24085](https://nvd.nist.gov/vuln/detail/CVE-2025-24085) | CoreMedia | Use After Free | Privilege Escalation | 17.7.6, 18.3 |
| [CVE-2026-145400](https://nvd.nist.gov/vuln/detail/CVE-2026-145400) | CoreMedia | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-132531](https://nvd.nist.gov/vuln/detail/CVE-2026-132531) | CoreMedia | Uninitialized Memory | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-132418](https://nvd.nist.gov/vuln/detail/CVE-2026-132418) | CoreMedia | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-132405](https://nvd.nist.gov/vuln/detail/CVE-2026-132405) | CoreMedia | Uninitialized Memory | Memory Disclosure | 26.7.4 |
| [CVE-2026-112706](https://nvd.nist.gov/vuln/detail/CVE-2026-112706) | CoreMedia | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112688](https://nvd.nist.gov/vuln/detail/CVE-2026-112688) | CoreMedia | Memory Error | Code Execution | 26.7, 27.2 |
| [CVE-2026-86992](https://nvd.nist.gov/vuln/detail/CVE-2026-86992) | CoreMedia | Memory Error | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-86990](https://nvd.nist.gov/vuln/detail/CVE-2026-86990) | CoreMedia | Permission Error | Camera, Microphone or Input Capture | 18.7.11, 26.7.2, 27.2 |
| [CVE-2026-86982](https://nvd.nist.gov/vuln/detail/CVE-2026-86982) | CoreMedia | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-86913](https://nvd.nist.gov/vuln/detail/CVE-2026-86913) | CoreMedia | Use After Free | Memory Corruption | 26.7, 27 |
| [CVE-2026-86876](https://nvd.nist.gov/vuln/detail/CVE-2026-86876) | CoreMedia | Out-of-Bounds Write | Sandbox Escape | 26.7, 27 |
| [CVE-2026-65344](https://nvd.nist.gov/vuln/detail/CVE-2026-65344) | CoreMedia | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-64752](https://nvd.nist.gov/vuln/detail/CVE-2026-64752) | CoreMedia | Memory Error | Code Execution | 27 |
| [CVE-2026-43802](https://nvd.nist.gov/vuln/detail/CVE-2026-43802) | CoreVideo | Out-of-Bounds Write | Crash or Denial of Service | 18.7.10 |
| [CVE-2026-43711](https://nvd.nist.gov/vuln/detail/CVE-2026-43711) | CoreMedia | Memory Error | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43702](https://nvd.nist.gov/vuln/detail/CVE-2026-43702) | CoreMedia Video Toolbox | Memory Error | Memory Corruption | 26.6 |
| [CVE-2026-20690](https://nvd.nist.gov/vuln/detail/CVE-2026-20690) | CoreMedia | Out-of-Bounds Access | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2026-20609](https://nvd.nist.gov/vuln/detail/CVE-2026-20609) | CoreMedia | Memory Error | Memory Disclosure | 18.7.5, 26.3 |
| [CVE-2025-43372](https://nvd.nist.gov/vuln/detail/CVE-2025-43372) | CoreMedia | Input Validation Error | Memory Corruption | 26 |
| [CVE-2025-43230](https://nvd.nist.gov/vuln/detail/CVE-2025-43230) | CoreMedia Playback | Permission Error | Data Exposure | 17.7.9, 18.6 |
| [CVE-2025-43210](https://nvd.nist.gov/vuln/detail/CVE-2025-43210) | CoreMedia | Out-of-Bounds Access | Memory Corruption | 17.7.9, 18.6 |
| [CVE-2025-31239](https://nvd.nist.gov/vuln/detail/CVE-2025-31239) | CoreMedia | Use After Free | Crash or Denial of Service | 17.7.7, 18.5 |
| [CVE-2025-31233](https://nvd.nist.gov/vuln/detail/CVE-2025-31233) | CoreMedia | Input Validation Error | Memory Corruption | 17.7.7, 18.5 |
| [CVE-2025-30454](https://nvd.nist.gov/vuln/detail/CVE-2025-30454) | CoreMedia Playback | File or Path Error | Data Exposure | 18.4 |
| [CVE-2025-24211](https://nvd.nist.gov/vuln/detail/CVE-2025-24211) | CoreMedia | Memory Error | Memory Corruption | 17.7.6, 18.4 |
| [CVE-2025-24190](https://nvd.nist.gov/vuln/detail/CVE-2025-24190) | CoreMedia | Memory Error | Memory Corruption | 17.7.6, 18.4 |
| [CVE-2025-24184](https://nvd.nist.gov/vuln/detail/CVE-2025-24184) | CoreMedia Playback | Memory Error | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2025-24124](https://nvd.nist.gov/vuln/detail/CVE-2025-24124) | CoreMedia | Not Published | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2025-24123](https://nvd.nist.gov/vuln/detail/CVE-2025-24123) | CoreMedia | Not Published | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2024-44273](https://nvd.nist.gov/vuln/detail/CVE-2024-44273) | CoreMedia Playback | File or Path Error | Data Exposure | 18.1 |
| [CVE-2024-27873](https://nvd.nist.gov/vuln/detail/CVE-2024-27873) | CoreMedia | Out-of-Bounds Write | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2024-27831](https://nvd.nist.gov/vuln/detail/CVE-2024-27831) | CoreMedia | Out-of-Bounds Write | Code Execution | 16.7.8, 17.5 |
| [CVE-2024-27817](https://nvd.nist.gov/vuln/detail/CVE-2024-27817) | CoreMedia | Not Published | Kernel Code Execution | 16.7.8, 17.5 |
| [CVE-2024-1580](https://nvd.nist.gov/vuln/detail/CVE-2024-1580) | CoreMedia | Out-of-Bounds Write | Code Execution | 16.7.7, 17.4.1 |
| [CVE-2022-32828](https://nvd.nist.gov/vuln/detail/CVE-2022-32828) | CoreMedia | Memory Error | Kernel Memory Access | 15.6 |
| [CVE-2022-22598](https://nvd.nist.gov/vuln/detail/CVE-2022-22598) | CoreMedia | Permission Error | Data Exposure | 15.4 |

## Accessibility, VoiceOver, Voice Control, Liblouis and others

Helps people with limited vision, hearing or movement use the device.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-113919](https://nvd.nist.gov/vuln/detail/CVE-2026-113919) | Accessibility | Unprotected Data | Data Exposure | 27.3 |
| [CVE-2026-64761](https://nvd.nist.gov/vuln/detail/CVE-2026-64761) | Accessibility | Unprotected Data | Installed Apps Exposure | 27 |
| [CVE-2026-64732](https://nvd.nist.gov/vuln/detail/CVE-2026-64732) | Accessibility | Not Published | Lock Screen or Physical Access | 18.7.10, 26.6 |
| [CVE-2026-43664](https://nvd.nist.gov/vuln/detail/CVE-2026-43664) | Accessibility | Unprotected Data | Data Exposure | 26.7, 27 |
| [CVE-2026-20674](https://nvd.nist.gov/vuln/detail/CVE-2026-20674) | Accessibility | Unprotected Data | Lock Screen or Physical Access | 26.3 |
| [CVE-2026-20661](https://nvd.nist.gov/vuln/detail/CVE-2026-20661) | VoiceOver | Permission Error | Lock Screen or Physical Access | 18.7.5, 26.3 |
| [CVE-2026-20655](https://nvd.nist.gov/vuln/detail/CVE-2026-20655) | Live Captions | Permission Error | Lock Screen or Physical Access | 18.7.5, 26.3 |
| [CVE-2026-20645](https://nvd.nist.gov/vuln/detail/CVE-2026-20645) | Accessibility | User Interface Error | Lock Screen or Physical Access | 18.7.5, 26.3 |
| [CVE-2026-20605](https://nvd.nist.gov/vuln/detail/CVE-2026-20605) | Voice Control | Memory Error | Crash or Denial of Service | 18.7.5 |
| [CVE-2025-43442](https://nvd.nist.gov/vuln/detail/CVE-2025-43442) | Accessibility | Permission Error | Installed Apps Exposure | 18.7.2, 26.1 |
| [CVE-2025-43217](https://nvd.nist.gov/vuln/detail/CVE-2025-43217) | Accessibility | Not Published | Camera, Microphone or Input Capture | 17.7.9, 18.6 |
| [CVE-2025-31229](https://nvd.nist.gov/vuln/detail/CVE-2025-31229) | Accessibility | Logic Error | Data Exposure | 18.6 |
| [CVE-2025-24202](https://nvd.nist.gov/vuln/detail/CVE-2025-24202) | Accessibility | Unprotected Data | Data Exposure | 18.4 |
| [CVE-2025-24141](https://nvd.nist.gov/vuln/detail/CVE-2025-24141) | Accessibility | Authentication Error | Lock Screen or Physical Access | 18.3 |
| [CVE-2024-54485](https://nvd.nist.gov/vuln/detail/CVE-2024-54485) | VoiceOver | Not Published | Lock Screen or Physical Access | 17.7.3, 18.2 |
| [CVE-2024-44274](https://nvd.nist.gov/vuln/detail/CVE-2024-44274) | Accessibility | Authentication Error | Lock Screen or Physical Access | 17.7.1, 18.1 |
| [CVE-2024-44261](https://nvd.nist.gov/vuln/detail/CVE-2024-44261) | VoiceOver | Lock Screen Error | Lock Screen or Physical Access | 17.7.1, 18.1 |
| [CVE-2024-44171](https://nvd.nist.gov/vuln/detail/CVE-2024-44171) | Accessibility | Not Published | Lock Screen or Physical Access | 17.7, 18 |
| [CVE-2024-40852](https://nvd.nist.gov/vuln/detail/CVE-2024-40852) | Accessibility | Lock Screen Error | Lock Screen or Physical Access | 18 |
| [CVE-2024-40830](https://nvd.nist.gov/vuln/detail/CVE-2024-40830) | Accessibility | Unprotected Data | Installed Apps Exposure | 18 |
| [CVE-2024-40829](https://nvd.nist.gov/vuln/detail/CVE-2024-40829) | VoiceOver | Not Published | Lock Screen or Physical Access | 16.7.9, 17.6 |
| [CVE-2024-27796](https://nvd.nist.gov/vuln/detail/CVE-2024-27796) | Voice Control | Not Published | Privilege Escalation | 16.7.8, 17.5 |
| [CVE-2024-23291](https://nvd.nist.gov/vuln/detail/CVE-2024-23291) | Accessibility | Unprotected Data | Data Exposure | 17.4 |
| [CVE-2024-23262](https://nvd.nist.gov/vuln/detail/CVE-2024-23262) | Accessibility | Permission Error | Spoofing | 16.7.6, 17.4 |
| [CVE-2024-23243](https://nvd.nist.gov/vuln/detail/CVE-2024-23243) | Accessibility | Unprotected Data | Data Exposure | 17.4 |
| [CVE-2023-42937](https://nvd.nist.gov/vuln/detail/CVE-2023-42937) | Accessibility | Unprotected Data | Data Exposure | 16.7.5, 17.2 |
| [CVE-2023-40529](https://nvd.nist.gov/vuln/detail/CVE-2023-40529) | Accessibility | Unprotected Data | Lock Screen or Physical Access | 17 |
| [CVE-2023-40442](https://nvd.nist.gov/vuln/detail/CVE-2023-40442) | Accessibility | Unprotected Data | Data Exposure | 15.7.8, 16.6 |
| [CVE-2023-32400](https://nvd.nist.gov/vuln/detail/CVE-2023-32400) | Accessibility | Not Published | Privacy Permission Bypass | 16.5 |
| [CVE-2023-32388](https://nvd.nist.gov/vuln/detail/CVE-2023-32388) | Accessibility | Unprotected Data | Privacy Permission Bypass | 15.7.6, 16.5 |
| [CVE-2023-23541](https://nvd.nist.gov/vuln/detail/CVE-2023-23541) | Accessibility | Unprotected Data | Data Exposure | 15.7.4, 16.4 |
| [CVE-2022-46724](https://nvd.nist.gov/vuln/detail/CVE-2022-46724) | Magnifier | Lock Screen Error | Lock Screen or Physical Access | 16.4 |
| [CVE-2022-46717](https://nvd.nist.gov/vuln/detail/CVE-2022-46717) | Accessibility | Logic Error | Lock Screen or Physical Access | 16.2 |
| [CVE-2022-26981](https://nvd.nist.gov/vuln/detail/CVE-2022-26981) | Liblouis | Not Published | Code Execution | 15.6 |
| [CVE-2022-22671](https://nvd.nist.gov/vuln/detail/CVE-2022-22671) | VoiceOver | Authentication Error | Lock Screen or Physical Access | 15.4 |
| [CVE-2021-30902](https://nvd.nist.gov/vuln/detail/CVE-2021-30902) | Voice Control | Use After Free | Code Execution | 15.1 |

## APFS, Storage, StorageKit, copyfile and others

Stores and manages files on the device, on connected drives and in disk images.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132412](https://nvd.nist.gov/vuln/detail/CVE-2026-132412) | AppleFSCompression | Uninitialized Memory | Kernel Memory Access | 27.2 |
| [CVE-2026-132402](https://nvd.nist.gov/vuln/detail/CVE-2026-132402) | Storage | Permission Error | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-114016](https://nvd.nist.gov/vuln/detail/CVE-2026-114016) | Storage | Permission Error | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-113928](https://nvd.nist.gov/vuln/detail/CVE-2026-113928) | APFS | Out-of-Bounds Write | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-112554](https://nvd.nist.gov/vuln/detail/CVE-2026-112554) | IOStorageFamily | Out-of-Bounds Read | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112487](https://nvd.nist.gov/vuln/detail/CVE-2026-112487) | Storage | File or Path Error | Privilege Escalation | 26.7.2, 27.2 |
| [CVE-2026-112456](https://nvd.nist.gov/vuln/detail/CVE-2026-112456) | HFS | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-86966](https://nvd.nist.gov/vuln/detail/CVE-2026-86966) | copyfile | File or Path Error | File Access | 26.7.2, 27 |
| [CVE-2026-84552](https://nvd.nist.gov/vuln/detail/CVE-2026-84552) | Disk Images | Memory Error | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84523](https://nvd.nist.gov/vuln/detail/CVE-2026-84523) | APFS | Out-of-Bounds Write | Kernel Memory Access | 26.7, 27 |
| [CVE-2026-84519](https://nvd.nist.gov/vuln/detail/CVE-2026-84519) | AppleDouble | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84510](https://nvd.nist.gov/vuln/detail/CVE-2026-84510) | exFAT | Buffer Overflow | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-65399](https://nvd.nist.gov/vuln/detail/CVE-2026-65399) | copyfile | Signature Check Error | Security Check Bypass | 26.7, 27 |
| [CVE-2026-65387](https://nvd.nist.gov/vuln/detail/CVE-2026-65387) | AppleFSCompression | Out-of-Bounds Read | Kernel Memory Access | 26.7.4, 27.2 |
| [CVE-2026-65348](https://nvd.nist.gov/vuln/detail/CVE-2026-65348) | Storage | Permission Error | File Access | 26.7, 27 |
| [CVE-2026-65345](https://nvd.nist.gov/vuln/detail/CVE-2026-65345) | Storage | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-64705](https://nvd.nist.gov/vuln/detail/CVE-2026-64705) | HFS | Buffer Overflow | Kernel Memory Access | 26.6 |
| [CVE-2026-64695](https://nvd.nist.gov/vuln/detail/CVE-2026-64695) | APFS | Memory Error | Kernel Memory Access | 18.7.10 |
| [CVE-2026-43785](https://nvd.nist.gov/vuln/detail/CVE-2026-43785) | File Bookmark | Permission Error | File Access | 27 |
| [CVE-2026-43776](https://nvd.nist.gov/vuln/detail/CVE-2026-43776) | AppleDouble | Buffer Overflow | Code Execution | 18.7.10, 26.6 |
| [CVE-2026-28996](https://nvd.nist.gov/vuln/detail/CVE-2026-28996) | Storage | Race Condition | Data Exposure | 18.7.10, 26.5 |
| [CVE-2026-28959](https://nvd.nist.gov/vuln/detail/CVE-2026-28959) | APFS | Buffer Overflow | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2025-43355](https://nvd.nist.gov/vuln/detail/CVE-2025-43355) | MobileStorageMounter | Type Confusion | Crash or Denial of Service | 18.7, 26 |
| [CVE-2025-43220](https://nvd.nist.gov/vuln/detail/CVE-2025-43220) | copyfile | File or Path Error | Data Exposure | 17.7.9 |
| [CVE-2025-30456](https://nvd.nist.gov/vuln/detail/CVE-2025-30456) | DiskArbitration | File or Path Error | Privilege Escalation | 18.4 |
| [CVE-2024-54541](https://nvd.nist.gov/vuln/detail/CVE-2024-54541) | APFS | Not Published | Data Exposure | 18.2 |
| [CVE-2024-27848](https://nvd.nist.gov/vuln/detail/CVE-2024-27848) | StorageKit | Permission Error | Privilege Escalation | 17.5 |
| [CVE-2024-27832](https://nvd.nist.gov/vuln/detail/CVE-2024-27832) | Disk Images | Not Published | Privilege Escalation | 17.5 |
| [CVE-2023-41968](https://nvd.nist.gov/vuln/detail/CVE-2023-41968) | StorageKit | File or Path Error | File Access | 17 |
| [CVE-2023-41068](https://nvd.nist.gov/vuln/detail/CVE-2023-41068) | MobileStorageMounter | Permission Error | Privilege Escalation | 16.7, 17 |
| [CVE-2023-32376](https://nvd.nist.gov/vuln/detail/CVE-2023-32376) | StorageKit | Permission Error | File Access | 16.5 |
| [CVE-2022-42861](https://nvd.nist.gov/vuln/detail/CVE-2022-42861) | File System | Not Published | Sandbox Escape | 15.7.2, 16.2 |
| [CVE-2022-32832](https://nvd.nist.gov/vuln/detail/CVE-2022-32832) | APFS | Memory Error | Kernel Code Execution | 15.6 |
| [CVE-2022-32819](https://nvd.nist.gov/vuln/detail/CVE-2022-32819) | File System Events | Logic Error | Privilege Escalation | 15.6 |
| [CVE-2021-30923](https://nvd.nist.gov/vuln/detail/CVE-2021-30923) | File System | Race Condition | Kernel Code Execution | 15.1 |

## Siri, CoreSpeech

Listens to voice requests, answers questions and controls apps.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-145439](https://nvd.nist.gov/vuln/detail/CVE-2026-145439) | CoreSpeech | Permission Error | Privacy Permission Bypass | 27.3 |
| [CVE-2026-132382](https://nvd.nist.gov/vuln/detail/CVE-2026-132382) | Siri | File or Path Error | File Access | 26.7.4, 27.3 |
| [CVE-2026-112685](https://nvd.nist.gov/vuln/detail/CVE-2026-112685) | Siri | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-112658](https://nvd.nist.gov/vuln/detail/CVE-2026-112658) | Siri | Input Validation Error | Data Exposure | 27.2 |
| [CVE-2026-86921](https://nvd.nist.gov/vuln/detail/CVE-2026-86921) | Siri | Permission Error | File Access | 26.7, 27 |
| [CVE-2026-86884](https://nvd.nist.gov/vuln/detail/CVE-2026-86884) | Siri | Permission Error | Data Exposure | 27 |
| [CVE-2026-84614](https://nvd.nist.gov/vuln/detail/CVE-2026-84614) † | Siri | Logic Error | Lock Screen or Physical Access | 26.7.2, 27 |
| [CVE-2026-43800](https://nvd.nist.gov/vuln/detail/CVE-2026-43800) | Siri | Unprotected Data | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-28856](https://nvd.nist.gov/vuln/detail/CVE-2026-28856) † | Siri | Authentication Error | Lock Screen or Physical Access | 26.4 |
| [CVE-2025-43454](https://nvd.nist.gov/vuln/detail/CVE-2025-43454) | Siri | Not Published | Protection Not Applied | 18.7.2, 26.1 |
| [CVE-2025-43399](https://nvd.nist.gov/vuln/detail/CVE-2025-43399) | Siri | Unprotected Data | Data Exposure | 18.7.2 |
| [CVE-2025-31183](https://nvd.nist.gov/vuln/detail/CVE-2025-31183) | Siri | Permission Error | Data Exposure | 18.4 |
| [CVE-2025-30468](https://nvd.nist.gov/vuln/detail/CVE-2025-30468) | Siri | Not Published | Lock Screen or Physical Access | 26 |
| [CVE-2025-24217](https://nvd.nist.gov/vuln/detail/CVE-2025-24217) | Siri | Unprotected Data | Data Exposure | 18.4 |
| [CVE-2025-24214](https://nvd.nist.gov/vuln/detail/CVE-2025-24214) | Siri | Unprotected Data | Data Exposure | 18.4 |
| [CVE-2025-24205](https://nvd.nist.gov/vuln/detail/CVE-2025-24205) | Siri | Permission Error | Data Exposure | 17.7.6, 18.4 |
| [CVE-2024-54470](https://nvd.nist.gov/vuln/detail/CVE-2024-54470) † | Siri | Logic Error | Lock Screen or Physical Access | 17.7.1, 18.1 |
| [CVE-2024-44278](https://nvd.nist.gov/vuln/detail/CVE-2024-44278) | Siri | Unprotected Data | Data Exposure | 17.7.1, 18.1 |
| [CVE-2024-44263](https://nvd.nist.gov/vuln/detail/CVE-2024-44263) | Siri | Logic Error | Data Exposure | 18.1 |
| [CVE-2024-44205](https://nvd.nist.gov/vuln/detail/CVE-2024-44205) | Siri | Unprotected Data | Data Exposure | 16.7.9, 17.6 |
| [CVE-2024-44200](https://nvd.nist.gov/vuln/detail/CVE-2024-44200) | Siri | Unprotected Data | Data Exposure | 18.1 |
| [CVE-2024-44194](https://nvd.nist.gov/vuln/detail/CVE-2024-44194) | Siri | Unprotected Data | Data Exposure | 18.1 |
| [CVE-2024-44180](https://nvd.nist.gov/vuln/detail/CVE-2024-44180) † | Siri | Not Published | Lock Screen or Physical Access | 18 |
| [CVE-2024-44179](https://nvd.nist.gov/vuln/detail/CVE-2024-44179) † | Siri | Lock Screen Error | Lock Screen or Physical Access | 17.7, 18 |
| [CVE-2024-44170](https://nvd.nist.gov/vuln/detail/CVE-2024-44170) | Siri | Unprotected Data | Data Exposure | 18 |
| [CVE-2024-44139](https://nvd.nist.gov/vuln/detail/CVE-2024-44139) † | Siri | Not Published | Lock Screen or Physical Access | 18 |
| [CVE-2024-40851](https://nvd.nist.gov/vuln/detail/CVE-2024-40851) † | Siri | Lock Screen Error | Lock Screen or Physical Access | 18.1 |
| [CVE-2024-40822](https://nvd.nist.gov/vuln/detail/CVE-2024-40822) † | Siri | Lock Screen Error | Lock Screen or Physical Access | 16.7.9, 17.6 |
| [CVE-2024-40786](https://nvd.nist.gov/vuln/detail/CVE-2024-40786) | Siri | Not Published | Data Exposure | 16.7.9, 17.6 |
| [CVE-2024-27819](https://nvd.nist.gov/vuln/detail/CVE-2024-27819) † | Siri | Lock Screen Error | Lock Screen or Physical Access | 17.5 |
| [CVE-2023-42946](https://nvd.nist.gov/vuln/detail/CVE-2023-42946) | Siri | Unprotected Data | Data Exposure | 17.1 |
| [CVE-2023-40428](https://nvd.nist.gov/vuln/detail/CVE-2023-40428) | Siri | Cache Error | Data Exposure | 17 |
| [CVE-2023-32394](https://nvd.nist.gov/vuln/detail/CVE-2023-32394) † | Siri | Not Published | Lock Screen or Physical Access | 16.5 |
| [CVE-2021-30875](https://nvd.nist.gov/vuln/detail/CVE-2021-30875) † | Siri | Lock Screen Error | Lock Screen or Physical Access | 15.1 |

## Wi-Fi, Airport, 802.1X, Wi-Fi Connectivity

Connects the device to Wi-Fi networks.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132526](https://nvd.nist.gov/vuln/detail/CVE-2026-132526) | Wi-Fi | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113909](https://nvd.nist.gov/vuln/detail/CVE-2026-113909) | Wi-Fi | Memory Error | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112622](https://nvd.nist.gov/vuln/detail/CVE-2026-112622) | Wi-Fi | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112620](https://nvd.nist.gov/vuln/detail/CVE-2026-112620) | Wi-Fi | Denial of Service | Crash or Denial of Service | 27.2 |
| [CVE-2026-86980](https://nvd.nist.gov/vuln/detail/CVE-2026-86980) | Wi-Fi | Memory Error | Memory Corruption | 26.7.4, 27.2 |
| [CVE-2026-86957](https://nvd.nist.gov/vuln/detail/CVE-2026-86957) | Wi-Fi | Out-of-Bounds Read | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-86953](https://nvd.nist.gov/vuln/detail/CVE-2026-86953) | Wi-Fi | Out-of-Bounds Write | Crash or Denial of Service | 27 |
| [CVE-2026-84636](https://nvd.nist.gov/vuln/detail/CVE-2026-84636) | Wi-Fi Connectivity | Permission Error | Data Exposure | 27 |
| [CVE-2026-64726](https://nvd.nist.gov/vuln/detail/CVE-2026-64726) | Wi-Fi | Memory Error | Memory Corruption | 18.7.10, 26.6 |
| [CVE-2026-43674](https://nvd.nist.gov/vuln/detail/CVE-2026-43674) | Wi-Fi | Authentication Error | Lock Screen or Physical Access | 27 |
| [CVE-2026-28994](https://nvd.nist.gov/vuln/detail/CVE-2026-28994) | Wi-Fi | Use After Free | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28865](https://nvd.nist.gov/vuln/detail/CVE-2026-28865) | 802.1X | Authentication Error | Network Interception | 18.7.7, 26.4 |
| [CVE-2026-28819](https://nvd.nist.gov/vuln/detail/CVE-2026-28819) | Wi-Fi | Out-of-Bounds Write | Kernel Code Execution | 18.7.9 |
| [CVE-2026-20621](https://nvd.nist.gov/vuln/detail/CVE-2026-20621) | Wi-Fi | Memory Error | Kernel Memory Access | 18.7.5, 26.3 |
| [CVE-2025-43374](https://nvd.nist.gov/vuln/detail/CVE-2025-43374) | Wi-Fi | Out-of-Bounds Read | Kernel Memory Access | 17.7.7, 18.5 |
| [CVE-2025-31216](https://nvd.nist.gov/vuln/detail/CVE-2025-31216) | Wi-Fi | Not Published | Lock Screen or Physical Access | 17.7.7, 18.5 |
| [CVE-2024-44227](https://nvd.nist.gov/vuln/detail/CVE-2024-44227) | Wi-Fi | Memory Error | Kernel Memory Access | 18 |
| [CVE-2024-40856](https://nvd.nist.gov/vuln/detail/CVE-2024-40856) | Wi-Fi | Encryption Error | Other | 18 |
| [CVE-2023-40384](https://nvd.nist.gov/vuln/detail/CVE-2023-40384) | Airport | Permission Error | Data Exposure | 17 |
| [CVE-2023-38610](https://nvd.nist.gov/vuln/detail/CVE-2023-38610) | Wi-Fi | Memory Error | Kernel Memory Access | 17 |
| [CVE-2023-32389](https://nvd.nist.gov/vuln/detail/CVE-2023-32389) | Wi-Fi | Unprotected Data | Kernel Memory Access | 16.5 |
| [CVE-2022-46709](https://nvd.nist.gov/vuln/detail/CVE-2022-46709) | Wi-Fi | Memory Error | Kernel Code Execution | 16 |
| [CVE-2022-32927](https://nvd.nist.gov/vuln/detail/CVE-2022-32927) | Wi-Fi | Memory Error | Crash or Denial of Service | 15.7.1, 16.1 |
| [CVE-2022-32925](https://nvd.nist.gov/vuln/detail/CVE-2022-32925) | Wi-Fi | Out-of-Bounds Write | Kernel Memory Access | 16 |
| [CVE-2022-32860](https://nvd.nist.gov/vuln/detail/CVE-2022-32860) | Wi-Fi | Out-of-Bounds Write | Kernel Code Execution | 15.6 |
| [CVE-2022-32847](https://nvd.nist.gov/vuln/detail/CVE-2022-32847) | Wi-Fi | Not Published | Kernel Memory Access | 15.6 |
| [CVE-2022-32837](https://nvd.nist.gov/vuln/detail/CVE-2022-32837) | Wi-Fi | Not Published | Kernel Memory Access | 15.6 |
| [CVE-2022-26762](https://nvd.nist.gov/vuln/detail/CVE-2022-26762) | Wi-Fi | Memory Error | Privilege Escalation | 15.5 |
| [CVE-2022-26760](https://nvd.nist.gov/vuln/detail/CVE-2022-26760) | Wi-Fi | Memory Error | Privilege Escalation | 15.5 |
| [CVE-2022-26745](https://nvd.nist.gov/vuln/detail/CVE-2022-26745) | Wi-Fi | Memory Error | Memory Disclosure | 15.5 |
| [CVE-2022-22668](https://nvd.nist.gov/vuln/detail/CVE-2022-22668) | Wi-Fi | Logic Error | Data Exposure | 15.4 |
| [CVE-2015-4142](https://nvd.nist.gov/vuln/detail/CVE-2015-4142) | Wi-Fi | Not Published | Crash or Denial of Service | 15.5 |

## Foundation, SQLite, libc, ICU and others

Gives apps basic functions for text, dates, databases and device information.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86989](https://nvd.nist.gov/vuln/detail/CVE-2026-86989) | MobileGestalt | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-86961](https://nvd.nist.gov/vuln/detail/CVE-2026-86961) | Foundation | Race Condition | Sandbox Escape | 27 |
| [CVE-2026-84612](https://nvd.nist.gov/vuln/detail/CVE-2026-84612) | DeviceCheck | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-65409](https://nvd.nist.gov/vuln/detail/CVE-2026-65409) | Foundation | Type Confusion | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-43714](https://nvd.nist.gov/vuln/detail/CVE-2026-43714) | Foundation | Input Validation Error | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-28973](https://nvd.nist.gov/vuln/detail/CVE-2026-28973) | libc | Integer Overflow | Sandbox Escape | 18.7.10, 26.6 |
| [CVE-2025-43532](https://nvd.nist.gov/vuln/detail/CVE-2025-43532) | Foundation | Out-of-Bounds Access | Crash or Denial of Service | 18.7.3, 26.2 |
| [CVE-2025-43518](https://nvd.nist.gov/vuln/detail/CVE-2025-43518) | Foundation | Logic Error | File Access | 26.2 |
| [CVE-2025-43299](https://nvd.nist.gov/vuln/detail/CVE-2025-43299) | libc | Denial of Service | Crash or Denial of Service | 18.7 |
| [CVE-2025-43295](https://nvd.nist.gov/vuln/detail/CVE-2025-43295) | libc | Denial of Service | Crash or Denial of Service | 18.7 |
| [CVE-2025-43209](https://nvd.nist.gov/vuln/detail/CVE-2025-43209) | ICU | Out-of-Bounds Access | Crash or Denial of Service | 17.7.9, 18.6 |
| [CVE-2025-30447](https://nvd.nist.gov/vuln/detail/CVE-2025-30447) | Foundation | Unprotected Data | Data Exposure | 17.7.6, 18.4 |
| [CVE-2025-6965](https://nvd.nist.gov/vuln/detail/CVE-2025-6965) | SQLite | Not Published | Memory Corruption | 18.6, 26 |
| [CVE-2024-54478](https://nvd.nist.gov/vuln/detail/CVE-2024-54478) | ICU | Out-of-Bounds Access | Crash or Denial of Service | 17.7.4, 18.2 |
| [CVE-2024-44282](https://nvd.nist.gov/vuln/detail/CVE-2024-44282) | Foundation | Out-of-Bounds Read | Data Exposure | 17.7.1, 18.1 |
| [CVE-2024-44255](https://nvd.nist.gov/vuln/detail/CVE-2024-44255) | App Support | File or Path Error | Unauthorized Action | 18.1 |
| [CVE-2024-27811](https://nvd.nist.gov/vuln/detail/CVE-2024-27811) | libiconv | Not Published | Privilege Escalation | 17.5 |
| [CVE-2024-27805](https://nvd.nist.gov/vuln/detail/CVE-2024-27805) | Core Data | Input Validation Error | Data Exposure | 16.7.8, 17.5 |
| [CVE-2024-27801](https://nvd.nist.gov/vuln/detail/CVE-2024-27801) | Foundation | Not Published | Privilege Escalation | 17.5 |
| [CVE-2024-27789](https://nvd.nist.gov/vuln/detail/CVE-2024-27789) | Foundation | Logic Error | Data Exposure | 16.7.8 |
| [CVE-2023-42893](https://nvd.nist.gov/vuln/detail/CVE-2023-42893) | Libsystem | Permission Error | Data Exposure | 16.7.3, 17.2 |
| [CVE-2023-41075](https://nvd.nist.gov/vuln/detail/CVE-2023-41075) | libpthread | Type Confusion | Kernel Code Execution | 15.7.4, 16.4 |
| [CVE-2023-40528](https://nvd.nist.gov/vuln/detail/CVE-2023-40528) | Core Data | Not Published | Privacy Permission Bypass | 17 |
| [CVE-2023-40446](https://nvd.nist.gov/vuln/detail/CVE-2023-40446) | libc | Memory Error | Code Execution | 16.7.2, 17.1 |
| [CVE-2023-32422](https://nvd.nist.gov/vuln/detail/CVE-2023-32422) | SQLite | Unprotected Data | Privacy Permission Bypass | 16.5 |
| [CVE-2023-27937](https://nvd.nist.gov/vuln/detail/CVE-2023-27937) | Foundation | Integer Overflow | Code Execution | 16.4 |
| [CVE-2023-23531](https://nvd.nist.gov/vuln/detail/CVE-2023-23531) | Foundation | Memory Error | Sandbox Escape | 16.3 |
| [CVE-2023-23530](https://nvd.nist.gov/vuln/detail/CVE-2023-23530) | Foundation | Memory Error | Sandbox Escape | 16.3 |
| [CVE-2022-32787](https://nvd.nist.gov/vuln/detail/CVE-2022-32787) | ICU | Out-of-Bounds Write | Code Execution | 15.6 |
| [CVE-2021-36690](https://nvd.nist.gov/vuln/detail/CVE-2021-36690) | SQLite | Not Published | Crash or Denial of Service | 16 |
| [CVE-2021-30944](https://nvd.nist.gov/vuln/detail/CVE-2021-30944) | SQLite | Logic Error | Data Exposure | 15.2 |

## SceneKit, RealityKit, ARKit, Compute Graph

Shows 3D scenes, effects and augmented reality in apps and games.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132483](https://nvd.nist.gov/vuln/detail/CVE-2026-132483) | Compute Graph | Out-of-Bounds Write | Memory Corruption | 27.3 |
| [CVE-2026-132386](https://nvd.nist.gov/vuln/detail/CVE-2026-132386) | SceneKit | Buffer Overflow | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132305](https://nvd.nist.gov/vuln/detail/CVE-2026-132305) † | RealityKit | Integer Overflow | Memory Corruption | 27.3 |
| [CVE-2026-113977](https://nvd.nist.gov/vuln/detail/CVE-2026-113977) | SceneKit | Integer Overflow | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113975](https://nvd.nist.gov/vuln/detail/CVE-2026-113975) | SceneKit | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113973](https://nvd.nist.gov/vuln/detail/CVE-2026-113973) | SceneKit | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113962](https://nvd.nist.gov/vuln/detail/CVE-2026-113962) | RealityKit | Out-of-Bounds Write | Memory Corruption | 27.3 |
| [CVE-2026-112491](https://nvd.nist.gov/vuln/detail/CVE-2026-112491) † | RealityKit | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112464](https://nvd.nist.gov/vuln/detail/CVE-2026-112464) | SceneKit | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112425](https://nvd.nist.gov/vuln/detail/CVE-2026-112425) | SceneKit | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112423](https://nvd.nist.gov/vuln/detail/CVE-2026-112423) | SceneKit | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-86991](https://nvd.nist.gov/vuln/detail/CVE-2026-86991) | SceneKit | Buffer Overflow | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-84632](https://nvd.nist.gov/vuln/detail/CVE-2026-84632) | SceneKit | Memory Error | Memory Corruption | 26.7, 27 |
| [CVE-2026-84620](https://nvd.nist.gov/vuln/detail/CVE-2026-84620) | SceneKit | Integer Overflow | Memory Corruption | 26.7, 27 |
| [CVE-2026-84611](https://nvd.nist.gov/vuln/detail/CVE-2026-84611) | SceneKit | Out-of-Bounds Write | Memory Corruption | 26.7, 27 |
| [CVE-2026-84546](https://nvd.nist.gov/vuln/detail/CVE-2026-84546) | SceneKit | Out-of-Bounds Write | Memory Corruption | 26.7, 27 |
| [CVE-2026-84532](https://nvd.nist.gov/vuln/detail/CVE-2026-84532) † | RealityKit | Out-of-Bounds Read | Memory Disclosure | 26.7, 27 |
| [CVE-2026-84526](https://nvd.nist.gov/vuln/detail/CVE-2026-84526) | SceneKit | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84487](https://nvd.nist.gov/vuln/detail/CVE-2026-84487) | SceneKit | Integer Overflow | Memory Disclosure | 26.7, 27 |
| [CVE-2026-64766](https://nvd.nist.gov/vuln/detail/CVE-2026-64766) | SceneKit | Integer Overflow | Code Execution | 18.7.10, 26.6 |
| [CVE-2026-64765](https://nvd.nist.gov/vuln/detail/CVE-2026-64765) | SceneKit | Integer Overflow | Code Execution | 18.7.10, 26.6 |
| [CVE-2026-64764](https://nvd.nist.gov/vuln/detail/CVE-2026-64764) | SceneKit | Out-of-Bounds Write | Code Execution | 18.7.10, 26.6 |
| [CVE-2026-64763](https://nvd.nist.gov/vuln/detail/CVE-2026-64763) | SceneKit | Out-of-Bounds Write | Code Execution | 18.7.10, 26.6 |
| [CVE-2026-28966](https://nvd.nist.gov/vuln/detail/CVE-2026-28966) † | RealityKit | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-28846](https://nvd.nist.gov/vuln/detail/CVE-2026-28846) | SceneKit | Buffer Overflow | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2025-24149](https://nvd.nist.gov/vuln/detail/CVE-2025-24149) | SceneKit | Out-of-Bounds Read | Data Exposure | 17.7.4, 18.3 |
| [CVE-2025-24127](https://nvd.nist.gov/vuln/detail/CVE-2025-24127) † | ARKit | Not Published | Crash or Denial of Service | 17.7.4, 18.3 |
| [CVE-2024-54501](https://nvd.nist.gov/vuln/detail/CVE-2024-54501) | SceneKit | Not Published | Crash or Denial of Service | 17.7.3, 18.2 |
| [CVE-2024-44218](https://nvd.nist.gov/vuln/detail/CVE-2024-44218) | SceneKit | Not Published | Memory Corruption | 17.7.1, 18.1 |
| [CVE-2024-44144](https://nvd.nist.gov/vuln/detail/CVE-2024-44144) | SceneKit | Buffer Overflow | Crash or Denial of Service | 17.7.1, 18 |
| [CVE-2024-44126](https://nvd.nist.gov/vuln/detail/CVE-2024-44126) † | ARKit | Not Published | Memory Corruption | 17.7, 18 |

## UIKit, CoreUI, CoreAnimation, Icons and others

Draws the interface of apps, such as buttons, menus, icons and animations.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-145436](https://nvd.nist.gov/vuln/detail/CVE-2026-145436) | CoreAnimation | Permission Error | Camera, Microphone or Input Capture | 27.3 |
| [CVE-2026-145386](https://nvd.nist.gov/vuln/detail/CVE-2026-145386) | AppKit | Logic Error | Data Exposure | 27.3 |
| [CVE-2026-132541](https://nvd.nist.gov/vuln/detail/CVE-2026-132541) | UIKit | Not Published | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-132511](https://nvd.nist.gov/vuln/detail/CVE-2026-132511) | CoreUI | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-132403](https://nvd.nist.gov/vuln/detail/CVE-2026-132403) | CoreUI | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-132401](https://nvd.nist.gov/vuln/detail/CVE-2026-132401) | CoreUI | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132400](https://nvd.nist.gov/vuln/detail/CVE-2026-132400) | CoreUI | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-112691](https://nvd.nist.gov/vuln/detail/CVE-2026-112691) | SwiftUI | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112635](https://nvd.nist.gov/vuln/detail/CVE-2026-112635) | UIKit | Permission Error | Data Exposure | 26.7.4, 27.2 |
| [CVE-2026-84594](https://nvd.nist.gov/vuln/detail/CVE-2026-84594) | UIKit | Logic Error | Data Exposure | 26.7.2, 27 |
| [CVE-2026-84575](https://nvd.nist.gov/vuln/detail/CVE-2026-84575) | CoreUI | Out-of-Bounds Write | Crash or Denial of Service | 27 |
| [CVE-2026-84571](https://nvd.nist.gov/vuln/detail/CVE-2026-84571) | CoreUI | Buffer Overflow | Crash or Denial of Service | 27 |
| [CVE-2026-84511](https://nvd.nist.gov/vuln/detail/CVE-2026-84511) | CoreUI | Out-of-Bounds Write | Crash or Denial of Service | 27 |
| [CVE-2026-84489](https://nvd.nist.gov/vuln/detail/CVE-2026-84489) | CoreUI | Buffer Overflow | Crash or Denial of Service | 18.7.10, 27 |
| [CVE-2026-64711](https://nvd.nist.gov/vuln/detail/CVE-2026-64711) | NSColorPanel | Permission Error | Data Exposure | 26.6 |
| [CVE-2026-43738](https://nvd.nist.gov/vuln/detail/CVE-2026-43738) | CoreUI | Memory Error | Memory Disclosure | 18.7.10, 27 |
| [CVE-2026-28964](https://nvd.nist.gov/vuln/detail/CVE-2026-28964) | CoreAnimation | User Interface Error | Data Exposure | 26.5 |
| [CVE-2026-20640](https://nvd.nist.gov/vuln/detail/CVE-2026-20640) | UIKit | User Interface Error | Lock Screen or Physical Access | 26.3 |
| [CVE-2026-20606](https://nvd.nist.gov/vuln/detail/CVE-2026-20606) | UIKit | Not Published | Privacy Permission Bypass | 18.7.5, 26.3 |
| [CVE-2025-46279](https://nvd.nist.gov/vuln/detail/CVE-2025-46279) | Icons | Permission Error | Installed Apps Exposure | 18.7.3, 26.2 |
| [CVE-2025-24090](https://nvd.nist.gov/vuln/detail/CVE-2025-24090) | Icons | Permission Error | Installed Apps Exposure | 18.3 |
| [CVE-2025-24089](https://nvd.nist.gov/vuln/detail/CVE-2025-24089) | Icons | Permission Error | Installed Apps Exposure | 18.3 |
| [CVE-2024-54497](https://nvd.nist.gov/vuln/detail/CVE-2024-54497) | QuartzCore | Not Published | Crash or Denial of Service | 17.7.4, 18.2 |
| [CVE-2024-27879](https://nvd.nist.gov/vuln/detail/CVE-2024-27879) | UIKit | Out-of-Bounds Access | Crash or Denial of Service | 17.7, 18 |
| [CVE-2024-23246](https://nvd.nist.gov/vuln/detail/CVE-2024-23246) | UIKit | Not Published | Sandbox Escape | 16.7.6, 17.4 |
| [CVE-2023-40449](https://nvd.nist.gov/vuln/detail/CVE-2023-40449) | CoreAnimation | Memory Error | Crash or Denial of Service | 16.7.2, 17.1 |
| [CVE-2023-40422](https://nvd.nist.gov/vuln/detail/CVE-2023-40422) | QuartzCore | Memory Error | Crash or Denial of Service | 17 |
| [CVE-2023-40420](https://nvd.nist.gov/vuln/detail/CVE-2023-40420) | CoreAnimation | Memory Error | Crash or Denial of Service | 16.7, 17 |
| [CVE-2022-22621](https://nvd.nist.gov/vuln/detail/CVE-2022-22621) | UIKit | Not Published | Lock Screen or Physical Access | 15.4 |
| [CVE-2021-30915](https://nvd.nist.gov/vuln/detail/CVE-2021-30915) | UIKit | Logic Error | Lock Screen or Physical Access | 15.1 |

## GPU Drivers, IOGPUFamily, Metal, Graphics Driver and others

Runs the graphics chip (GPU), which draws apps, games and effects.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2022-32793](https://nvd.nist.gov/vuln/detail/CVE-2022-32793) | GPU Drivers | Out-of-Bounds Write | Kernel Memory Access | 15.6, 16 |
| ⚠️ [CVE-2021-30900](https://nvd.nist.gov/vuln/detail/CVE-2021-30900) | GPU Drivers | Out-of-Bounds Write | Kernel Code Execution | 15.1 |
| [CVE-2026-86944](https://nvd.nist.gov/vuln/detail/CVE-2026-86944) | IOAcceleratorFamily | Out-of-Bounds Write | Crash or Denial of Service | 26.7 |
| [CVE-2026-84492](https://nvd.nist.gov/vuln/detail/CVE-2026-84492) | Graphics | Race Condition | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-64788](https://nvd.nist.gov/vuln/detail/CVE-2026-64788) | IOGPUFamily | Memory Error | Memory Corruption | 26.6.1 |
| [CVE-2026-43743](https://nvd.nist.gov/vuln/detail/CVE-2026-43743) | IOGPUFamily | Race Condition | Crash or Denial of Service | 26.5.2 |
| [CVE-2025-43234](https://nvd.nist.gov/vuln/detail/CVE-2025-43234) | Metal | Memory Error | Crash or Denial of Service | 18.6 |
| [CVE-2025-24257](https://nvd.nist.gov/vuln/detail/CVE-2025-24257) | IOGPUFamily | Out-of-Bounds Write | Kernel Memory Access | 18.4 |
| [CVE-2024-40854](https://nvd.nist.gov/vuln/detail/CVE-2024-40854) | GPU Drivers | Uninitialized Memory | Crash or Denial of Service | 17.7.1, 18.1 |
| [CVE-2024-27857](https://nvd.nist.gov/vuln/detail/CVE-2024-27857) | Metal | Out-of-Bounds Access | Code Execution | 17.5 |
| [CVE-2024-27802](https://nvd.nist.gov/vuln/detail/CVE-2024-27802) | Metal | Out-of-Bounds Read | Code Execution | 16.7.8, 17.5 |
| [CVE-2024-23264](https://nvd.nist.gov/vuln/detail/CVE-2024-23264) | Metal | Input Validation Error | Memory Disclosure | 16.7.6, 17.4 |
| [CVE-2023-40441](https://nvd.nist.gov/vuln/detail/CVE-2023-40441) | GPU Drivers | Denial of Service | Crash or Denial of Service | 17 |
| [CVE-2023-40431](https://nvd.nist.gov/vuln/detail/CVE-2023-40431) | GPU Drivers | Memory Error | Kernel Code Execution | 17 |
| [CVE-2023-40391](https://nvd.nist.gov/vuln/detail/CVE-2023-40391) | GPU Drivers | Memory Error | Kernel Memory Access | 17 |
| [CVE-2023-32407](https://nvd.nist.gov/vuln/detail/CVE-2023-32407) | Metal | Logic Error | Privacy Permission Bypass | 15.7.6, 16.5 |
| [CVE-2022-46702](https://nvd.nist.gov/vuln/detail/CVE-2022-46702) | GPU Drivers | Memory Error | Kernel Memory Access | 16.2 |
| [CVE-2022-42850](https://nvd.nist.gov/vuln/detail/CVE-2022-42850) | Graphics Driver | Memory Error | Kernel Code Execution | 16.2 |
| [CVE-2022-42846](https://nvd.nist.gov/vuln/detail/CVE-2022-42846) | Graphics Driver | Memory Error | Crash or Denial of Service | 15.7.2, 16.2 |
| [CVE-2022-32947](https://nvd.nist.gov/vuln/detail/CVE-2022-32947) | GPU Drivers | Memory Error | Kernel Code Execution | 16.1 |
| [CVE-2022-32939](https://nvd.nist.gov/vuln/detail/CVE-2022-32939) | Graphics Driver | Out-of-Bounds Access | Kernel Code Execution | 15.7.1, 16.1 |
| [CVE-2022-32903](https://nvd.nist.gov/vuln/detail/CVE-2022-32903) | GPU Drivers | Use After Free | Kernel Code Execution | 16 |
| [CVE-2022-32887](https://nvd.nist.gov/vuln/detail/CVE-2022-32887) | IOGPUFamily | Memory Error | Kernel Code Execution | 16 |
| [CVE-2022-32821](https://nvd.nist.gov/vuln/detail/CVE-2022-32821) | GPU Drivers | Memory Error | Kernel Code Execution | 15.6 |
| [CVE-2022-26751](https://nvd.nist.gov/vuln/detail/CVE-2022-26751) | AppleGraphicsControl | Memory Error | Code Execution | 15.5 |
| [CVE-2022-26744](https://nvd.nist.gov/vuln/detail/CVE-2022-26744) | GPU Drivers | Memory Error | Kernel Code Execution | 15.5, 16 |
| [CVE-2022-22667](https://nvd.nist.gov/vuln/detail/CVE-2022-22667) | GPU Drivers | Use After Free | Kernel Code Execution | 15.4 |
| [CVE-2022-22641](https://nvd.nist.gov/vuln/detail/CVE-2022-22641) | IOGPUFamily | Use After Free | Privilege Escalation | 15.4 |
| [CVE-2021-30914](https://nvd.nist.gov/vuln/detail/CVE-2021-30914) | GPU Drivers | Memory Error | Kernel Code Execution | 15.1 |

## AVEVideoEncoder

Encodes video with a special chip, for example during recording or video calls.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145426](https://nvd.nist.gov/vuln/detail/CVE-2026-145426) | Out-of-Bounds Write | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-132490](https://nvd.nist.gov/vuln/detail/CVE-2026-132490) | Out-of-Bounds Write | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-132485](https://nvd.nist.gov/vuln/detail/CVE-2026-132485) | Integer Overflow | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-114025](https://nvd.nist.gov/vuln/detail/CVE-2026-114025) | Out-of-Bounds Write | Code Execution | 26.7.2, 27.2 |
| [CVE-2026-112705](https://nvd.nist.gov/vuln/detail/CVE-2026-112705) | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112689](https://nvd.nist.gov/vuln/detail/CVE-2026-112689) | Out-of-Bounds Write | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112470](https://nvd.nist.gov/vuln/detail/CVE-2026-112470) | Out-of-Bounds Write | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112469](https://nvd.nist.gov/vuln/detail/CVE-2026-112469) | Out-of-Bounds Write | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112468](https://nvd.nist.gov/vuln/detail/CVE-2026-112468) | Out-of-Bounds Write | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112466](https://nvd.nist.gov/vuln/detail/CVE-2026-112466) | Out-of-Bounds Read | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112465](https://nvd.nist.gov/vuln/detail/CVE-2026-112465) | Out-of-Bounds Read | Kernel Memory Access | 27.2 |
| [CVE-2026-84616](https://nvd.nist.gov/vuln/detail/CVE-2026-84616) | Type Confusion | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84607](https://nvd.nist.gov/vuln/detail/CVE-2026-84607) | Race Condition | Kernel Code Execution | 26.7, 27 |
| [CVE-2026-65410](https://nvd.nist.gov/vuln/detail/CVE-2026-65410) | Not Published | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-64762](https://nvd.nist.gov/vuln/detail/CVE-2026-64762) | Out-of-Bounds Read | Crash or Denial of Service | 18.7.10 |
| [CVE-2026-64747](https://nvd.nist.gov/vuln/detail/CVE-2026-64747) | Buffer Overflow | Kernel Code Execution | 18.7.10, 26.6 |
| [CVE-2024-40771](https://nvd.nist.gov/vuln/detail/CVE-2024-40771) | Memory Error | Kernel Code Execution | 16.7.8, 17.5 |
| [CVE-2024-27841](https://nvd.nist.gov/vuln/detail/CVE-2024-27841) | Memory Error | Kernel Memory Access | 17.5 |
| [CVE-2023-42884](https://nvd.nist.gov/vuln/detail/CVE-2023-42884) | Unprotected Data | Kernel Memory Access | 16.7.3, 17.2 |
| [CVE-2022-42848](https://nvd.nist.gov/vuln/detail/CVE-2022-42848) | Logic Error | Kernel Code Execution | 15.7.2, 16.2 |
| [CVE-2022-32940](https://nvd.nist.gov/vuln/detail/CVE-2022-32940) | Out-of-Bounds Access | Kernel Code Execution | 16.1 |
| [CVE-2022-26740](https://nvd.nist.gov/vuln/detail/CVE-2022-26740) | Out-of-Bounds Write | Kernel Code Execution | 15.5 |
| [CVE-2022-26739](https://nvd.nist.gov/vuln/detail/CVE-2022-26739) | Out-of-Bounds Write | Kernel Code Execution | 15.5 |
| [CVE-2022-26738](https://nvd.nist.gov/vuln/detail/CVE-2022-26738) | Out-of-Bounds Write | Kernel Code Execution | 15.5 |
| [CVE-2022-26737](https://nvd.nist.gov/vuln/detail/CVE-2022-26737) | Out-of-Bounds Write | Kernel Code Execution | 15.5 |
| [CVE-2022-26736](https://nvd.nist.gov/vuln/detail/CVE-2022-26736) | Out-of-Bounds Write | Kernel Code Execution | 15.5 |
| [CVE-2022-22636](https://nvd.nist.gov/vuln/detail/CVE-2022-22636) | Out-of-Bounds Write | Kernel Code Execution | 15.4 |
| [CVE-2022-22635](https://nvd.nist.gov/vuln/detail/CVE-2022-22635) | Out-of-Bounds Write | Privilege Escalation | 15.4 |
| [CVE-2022-22634](https://nvd.nist.gov/vuln/detail/CVE-2022-22634) | Buffer Overflow | Kernel Code Execution | 15.4 |

## Sandbox, Sandbox Profiles, AppSandbox

Limits which files and functions each app can reach.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-84625](https://nvd.nist.gov/vuln/detail/CVE-2026-84625) | Sandbox Profiles | Permission Error | Data Exposure | 27 |
| [CVE-2026-84603](https://nvd.nist.gov/vuln/detail/CVE-2026-84603) | Sandbox Profiles | Permission Error | Data Exposure | 27 |
| [CVE-2026-84551](https://nvd.nist.gov/vuln/detail/CVE-2026-84551) | Sandbox | Logic Error | Security Check Bypass | 27 |
| [CVE-2026-64741](https://nvd.nist.gov/vuln/detail/CVE-2026-64741) | Sandbox Profiles | Permission Error | Data Exposure | 26.6 |
| [CVE-2026-28863](https://nvd.nist.gov/vuln/detail/CVE-2026-28863) | Sandbox Profiles | Permission Error | Data Exposure | 26.4 |
| [CVE-2026-20678](https://nvd.nist.gov/vuln/detail/CVE-2026-20678) | Sandbox Profiles | Permission Error | Data Exposure | 18.7.5, 26.3 |
| [CVE-2026-20628](https://nvd.nist.gov/vuln/detail/CVE-2026-20628) | Sandbox | Permission Error | Sandbox Escape | 18.7.5, 26.3 |
| [CVE-2025-43500](https://nvd.nist.gov/vuln/detail/CVE-2025-43500) | Sandbox Profiles | Unprotected Data | Data Exposure | 26.1 |
| [CVE-2025-43329](https://nvd.nist.gov/vuln/detail/CVE-2025-43329) | Sandbox | Permission Error | Sandbox Escape | 26 |
| [CVE-2025-24220](https://nvd.nist.gov/vuln/detail/CVE-2025-24220) | Sandbox Profiles | Permission Error | Data Exposure | 17.7.9, 18.4 |
| [CVE-2024-40863](https://nvd.nist.gov/vuln/detail/CVE-2024-40863) | Sandbox | Unprotected Data | Data Exposure | 18 |
| [CVE-2024-40824](https://nvd.nist.gov/vuln/detail/CVE-2024-40824) | Sandbox | Not Published | Privacy Permission Bypass | 17.6 |
| [CVE-2024-27871](https://nvd.nist.gov/vuln/detail/CVE-2024-27871) | Sandbox | File or Path Error | Data Exposure | 17.6 |
| [CVE-2024-23290](https://nvd.nist.gov/vuln/detail/CVE-2024-23290) | Sandbox | Logic Error | Data Exposure | 17.4 |
| [CVE-2024-23239](https://nvd.nist.gov/vuln/detail/CVE-2024-23239) | Sandbox | Race Condition | Data Exposure | 17.4 |
| [CVE-2023-42936](https://nvd.nist.gov/vuln/detail/CVE-2023-42936) | Sandbox | Unprotected Data | Data Exposure | 17.2 |
| [CVE-2023-42925](https://nvd.nist.gov/vuln/detail/CVE-2023-42925) | AppSandbox | Permission Error | Data Exposure | 17 |
| [CVE-2023-42839](https://nvd.nist.gov/vuln/detail/CVE-2023-42839) | Sandbox | Not Published | Data Exposure | 17.1 |
| [CVE-2023-42836](https://nvd.nist.gov/vuln/detail/CVE-2023-42836) | Sandbox | Logic Error | File Access | 17.1 |
| [CVE-2023-40452](https://nvd.nist.gov/vuln/detail/CVE-2023-40452) | Sandbox | Out-of-Bounds Access | File Access | 17 |
| [CVE-2023-32357](https://nvd.nist.gov/vuln/detail/CVE-2023-32357) | Sandbox | Permission Error | File Access | 16.5 |
| [CVE-2023-28178](https://nvd.nist.gov/vuln/detail/CVE-2023-28178) | Sandbox | Logic Error | Privacy Permission Bypass | 16.4 |
| [CVE-2022-42811](https://nvd.nist.gov/vuln/detail/CVE-2022-42811) | Sandbox | Permission Error | Data Exposure | 16.1 |
| [CVE-2022-32881](https://nvd.nist.gov/vuln/detail/CVE-2022-32881) | Sandbox | Logic Error | File Access | 16 |
| [CVE-2022-22655](https://nvd.nist.gov/vuln/detail/CVE-2022-22655) | Sandbox | Permission Error | Data Exposure | 15.4 |
| [CVE-2022-22600](https://nvd.nist.gov/vuln/detail/CVE-2022-22600) | Sandbox | Permission Error | Privacy Permission Bypass | 15.4 |
| [CVE-2021-30968](https://nvd.nist.gov/vuln/detail/CVE-2021-30968) | Sandbox | File or Path Error | Privacy Permission Bypass | 15.2 |
| [CVE-2021-30947](https://nvd.nist.gov/vuln/detail/CVE-2021-30947) | Sandbox | Permission Error | File Access | 15.2 |

## Security, Transparency, AppleKeyStore, CoreCrypto

Manages encryption, certificates and keys that protect data and connections.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2023-41991](https://nvd.nist.gov/vuln/detail/CVE-2023-41991) | Security | Signature Check Error | Security Check Bypass | 16.7, 17.0.1 |
| [CVE-2026-145394](https://nvd.nist.gov/vuln/detail/CVE-2026-145394) | Security | Logic Error | Crash or Denial of Service | 26.7.4 |
| [CVE-2026-113913](https://nvd.nist.gov/vuln/detail/CVE-2026-113913) | Security | Input Validation Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112652](https://nvd.nist.gov/vuln/detail/CVE-2026-112652) | Security | Logic Error | Security Check Bypass | 26.7.2, 27.2 |
| [CVE-2026-86881](https://nvd.nist.gov/vuln/detail/CVE-2026-86881) | Security | Signature Check Error | Security Check Bypass | 26.7, 27 |
| [CVE-2026-84593](https://nvd.nist.gov/vuln/detail/CVE-2026-84593) | AppleKeyStore | Use After Free | Crash or Denial of Service | 27 |
| [CVE-2026-84531](https://nvd.nist.gov/vuln/detail/CVE-2026-84531) | Security | Out-of-Bounds Write | Crash or Denial of Service | 27 |
| [CVE-2026-84508](https://nvd.nist.gov/vuln/detail/CVE-2026-84508) | Security | Permission Error | Data Exposure | 27 |
| [CVE-2026-65363](https://nvd.nist.gov/vuln/detail/CVE-2026-65363) | Security | Not Published | Sandbox Escape | 26.7.2, 27 |
| [CVE-2026-28864](https://nvd.nist.gov/vuln/detail/CVE-2026-28864) | Security | Permission Error | Data Exposure | 18.7.7, 26.4 |
| [CVE-2026-28860](https://nvd.nist.gov/vuln/detail/CVE-2026-28860) | Security | Input Validation Error | Unauthorized Action | 18.7.7, 26.4 |
| [CVE-2026-20637](https://nvd.nist.gov/vuln/detail/CVE-2026-20637) | AppleKeyStore | Use After Free | Crash or Denial of Service | 18.7.7, 26.3 |
| [CVE-2025-46290](https://nvd.nist.gov/vuln/detail/CVE-2025-46290) | Security | Logic Error | Crash or Denial of Service | 18.7.3, 26.2 |
| [CVE-2025-31221](https://nvd.nist.gov/vuln/detail/CVE-2025-31221) | Security | Integer Overflow | Memory Disclosure | 17.7.7, 18.5 |
| [CVE-2025-31213](https://nvd.nist.gov/vuln/detail/CVE-2025-31213) | Security | Unprotected Data | Data Exposure | 17.7.7 |
| [CVE-2025-30471](https://nvd.nist.gov/vuln/detail/CVE-2025-30471) | Security | Input Validation Error | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2024-54538](https://nvd.nist.gov/vuln/detail/CVE-2024-54538) | Security | Denial of Service | Crash or Denial of Service | 17.7.1, 18.1 |
| [CVE-2024-44184](https://nvd.nist.gov/vuln/detail/CVE-2024-44184) | Transparency | Permission Error | Data Exposure | 17.7, 18 |
| [CVE-2024-44123](https://nvd.nist.gov/vuln/detail/CVE-2024-44123) | Security | Permission Error | Data Exposure | 18 |
| [CVE-2024-40798](https://nvd.nist.gov/vuln/detail/CVE-2024-40798) | Security | Unprotected Data | Data Exposure | 16.7.9 |
| [CVE-2024-27884](https://nvd.nist.gov/vuln/detail/CVE-2024-27884) | Transparency | Permission Error | Data Exposure | 17.5 |
| [CVE-2024-23218](https://nvd.nist.gov/vuln/detail/CVE-2024-23218) | CoreCrypto | Encryption Error | Data Exposure | 16.7.6, 17.3 |
| [CVE-2023-42831](https://nvd.nist.gov/vuln/detail/CVE-2023-42831) | Security | Not Published | Data Exposure | 15.7.8 |
| [CVE-2023-40389](https://nvd.nist.gov/vuln/detail/CVE-2023-40389) | Transparency | Permission Error | Data Exposure | 17.2 |
| [CVE-2023-32367](https://nvd.nist.gov/vuln/detail/CVE-2023-32367) | Security | Permission Error | Data Exposure | 16.5 |
| [CVE-2023-23524](https://nvd.nist.gov/vuln/detail/CVE-2023-23524) | Security | Denial of Service | Crash or Denial of Service | 16.3.1 |
| [CVE-2022-42793](https://nvd.nist.gov/vuln/detail/CVE-2022-42793) | Security | Signature Check Error | Security Check Bypass | 15.7, 16 |
| [CVE-2022-26766](https://nvd.nist.gov/vuln/detail/CVE-2022-26766) | Security | Signature Check Error | Security Check Bypass | 15.5 |

## Accounts, Apple Account, Heimdal, AuthKit and others

Handles sign-in and accounts, such as the Apple Account and work accounts.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-145419](https://nvd.nist.gov/vuln/detail/CVE-2026-145419) | Accounts | Permission Error | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-113898](https://nvd.nist.gov/vuln/detail/CVE-2026-113898) | Accounts | Unprotected Data | Privacy Permission Bypass | 26.7.2, 27.2 |
| [CVE-2026-112612](https://nvd.nist.gov/vuln/detail/CVE-2026-112612) | Accounts | File or Path Error | Lock Screen or Physical Access | 26.7.2, 27.2 |
| [CVE-2026-112518](https://nvd.nist.gov/vuln/detail/CVE-2026-112518) | Heimdal | Signature Check Error | Spoofing | 27.2 |
| [CVE-2026-112446](https://nvd.nist.gov/vuln/detail/CVE-2026-112446) | Accounts | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-86942](https://nvd.nist.gov/vuln/detail/CVE-2026-86942) | Heimdal | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27 |
| [CVE-2026-84583](https://nvd.nist.gov/vuln/detail/CVE-2026-84583) | AuthKit | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-84533](https://nvd.nist.gov/vuln/detail/CVE-2026-84533) | Heimdal | Encryption Error | Network Interception | 27 |
| [CVE-2026-65404](https://nvd.nist.gov/vuln/detail/CVE-2026-65404) | Accounts | Permission Error | Privacy Permission Bypass | 18.7.10, 27 |
| [CVE-2026-65353](https://nvd.nist.gov/vuln/detail/CVE-2026-65353) | Apple Account | Permission Error | Data Exposure | 26.6 |
| [CVE-2026-64733](https://nvd.nist.gov/vuln/detail/CVE-2026-64733) | Accounts Framework | Unprotected Data | Data Exposure | 26.6 |
| [CVE-2026-64692](https://nvd.nist.gov/vuln/detail/CVE-2026-64692) | Heimdal | Out-of-Bounds Read | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43762](https://nvd.nist.gov/vuln/detail/CVE-2026-43762) | Single Sign-On | Not Published | Data Exposure | 26.6 |
| [CVE-2026-43730](https://nvd.nist.gov/vuln/detail/CVE-2026-43730) | AuthKit | Permission Error | Data Exposure | 26.6 |
| [CVE-2026-28988](https://nvd.nist.gov/vuln/detail/CVE-2026-28988) | Accounts | Permission Error | Privacy Permission Bypass | 26.5 |
| [CVE-2026-28877](https://nvd.nist.gov/vuln/detail/CVE-2026-28877) | Accounts | Permission Error | Data Exposure | 18.7.9, 26.4 |
| [CVE-2026-20683](https://nvd.nist.gov/vuln/detail/CVE-2026-20683) | Apple Account | Authentication Error | Privacy Permission Bypass | 27 |
| [CVE-2025-43455](https://nvd.nist.gov/vuln/detail/CVE-2025-43455) | Apple Account | Unprotected Data | Data Exposure | 26.1 |
| [CVE-2025-24221](https://nvd.nist.gov/vuln/detail/CVE-2025-24221) | Accounts | Permission Error | Data Exposure | 17.7.6, 18.4 |
| [CVE-2024-54488](https://nvd.nist.gov/vuln/detail/CVE-2024-54488) | Accounts | Logic Error | Lock Screen or Physical Access | 17.7.3, 18.2 |
| [CVE-2024-40864](https://nvd.nist.gov/vuln/detail/CVE-2024-40864) | Apple Account | Not Published | Network Interception | 18.2 |
| [CVE-2023-42919](https://nvd.nist.gov/vuln/detail/CVE-2023-42919) | Accounts | Unprotected Data | Data Exposure | 16.7.3, 17.2 |
| [CVE-2023-40439](https://nvd.nist.gov/vuln/detail/CVE-2023-40439) | Accounts | Unprotected Data | Data Exposure | 16.6 |
| [CVE-2023-34352](https://nvd.nist.gov/vuln/detail/CVE-2023-34352) | Accounts | Permission Error | Data Exposure | 16.5 |
| [CVE-2023-32361](https://nvd.nist.gov/vuln/detail/CVE-2023-32361) | AuthKit | Cache Error | Data Exposure | 17 |
| [CVE-2023-27928](https://nvd.nist.gov/vuln/detail/CVE-2023-27928) | Identity Services | Unprotected Data | Data Exposure | 15.7.4, 16.4 |
| [CVE-2022-42843](https://nvd.nist.gov/vuln/detail/CVE-2022-42843) | Accounts | Unprotected Data | Data Exposure | 16.2 |

## Photos, Photos Storage

Stores, shows and edits the photos and videos in the library.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132437](https://nvd.nist.gov/vuln/detail/CVE-2026-132437) | Photos Storage | Permission Error | Privacy Permission Bypass | 26.7.4, 27.3 |
| [CVE-2026-113894](https://nvd.nist.gov/vuln/detail/CVE-2026-113894) | Photos Storage | Permission Error | Data Exposure | 26.7.4, 27.2 |
| [CVE-2026-112676](https://nvd.nist.gov/vuln/detail/CVE-2026-112676) | Photos Storage | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112660](https://nvd.nist.gov/vuln/detail/CVE-2026-112660) | Photos Storage | Permission Error | Privacy Permission Bypass | 26.7.2, 27.2 |
| [CVE-2026-84629](https://nvd.nist.gov/vuln/detail/CVE-2026-84629) | Photos Storage | Permission Error | Data Exposure | 27 |
| [CVE-2026-84491](https://nvd.nist.gov/vuln/detail/CVE-2026-84491) | Photos | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-65397](https://nvd.nist.gov/vuln/detail/CVE-2026-65397) | Photos Storage | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-20642](https://nvd.nist.gov/vuln/detail/CVE-2026-20642) | Photos | Input Validation Error | Lock Screen or Physical Access | 26.3 |
| [CVE-2025-43428](https://nvd.nist.gov/vuln/detail/CVE-2025-43428) | Photos | Permission Error | Lock Screen or Physical Access | 26.2 |
| [CVE-2025-43391](https://nvd.nist.gov/vuln/detail/CVE-2025-43391) | Photos | Unprotected Data | Data Exposure | 26.1 |
| [CVE-2025-30469](https://nvd.nist.gov/vuln/detail/CVE-2025-30469) | Photos | Not Published | Lock Screen or Physical Access | 18.4 |
| [CVE-2025-30428](https://nvd.nist.gov/vuln/detail/CVE-2025-30428) | Photos | Not Published | Lock Screen or Physical Access | 17.7.6, 18.4 |
| [CVE-2024-40778](https://nvd.nist.gov/vuln/detail/CVE-2024-40778) | Photos Storage | Authentication Error | Lock Screen or Physical Access | 16.7.9, 17.6 |
| [CVE-2024-23255](https://nvd.nist.gov/vuln/detail/CVE-2024-23255) | Photos | Authentication Error | Lock Screen or Physical Access | 17.4 |
| [CVE-2024-23240](https://nvd.nist.gov/vuln/detail/CVE-2024-23240) | Photos | Not Published | Lock Screen or Physical Access | 17.4 |
| [CVE-2023-42949](https://nvd.nist.gov/vuln/detail/CVE-2023-42949) | Photos | Unprotected Data | Data Exposure | 17 |
| [CVE-2023-42934](https://nvd.nist.gov/vuln/detail/CVE-2023-42934) | Photos Storage | Unprotected Data | Data Exposure | 17 |
| [CVE-2023-42845](https://nvd.nist.gov/vuln/detail/CVE-2023-42845) | Photos | Authentication Error | Lock Screen or Physical Access | 17.1 |
| [CVE-2023-40520](https://nvd.nist.gov/vuln/detail/CVE-2023-40520) | Photos Storage | Not Published | Data Exposure | 17 |
| [CVE-2023-40456](https://nvd.nist.gov/vuln/detail/CVE-2023-40456) | Photos Storage | Not Published | Data Exposure | 17 |
| [CVE-2023-40393](https://nvd.nist.gov/vuln/detail/CVE-2023-40393) | Photos | Authentication Error | Lock Screen or Physical Access | 17 |
| [CVE-2023-32390](https://nvd.nist.gov/vuln/detail/CVE-2023-32390) | Photos | Not Published | Lock Screen or Physical Access | 16.5 |
| [CVE-2023-32365](https://nvd.nist.gov/vuln/detail/CVE-2023-32365) | Photos | Not Published | Lock Screen or Physical Access | 15.7.6, 16.5 |
| [CVE-2023-23523](https://nvd.nist.gov/vuln/detail/CVE-2023-23523) | Photos | Logic Error | Lock Screen or Physical Access | 16.4 |
| [CVE-2022-32943](https://nvd.nist.gov/vuln/detail/CVE-2022-32943) | Photos | Out-of-Bounds Access | Lock Screen or Physical Access | 16.2 |
| [CVE-2022-32918](https://nvd.nist.gov/vuln/detail/CVE-2022-32918) | Photos | Unprotected Data | Privacy Permission Bypass | 16 |

## LaunchServices, CoreServices, CoreTypes, PluginKit and others

Knows which apps are installed and opens files, links and extensions with the right app.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-43657](https://nvd.nist.gov/vuln/detail/CVE-2026-43657) | LaunchServices | Permission Error | Installed Apps Exposure | 26.5 |
| [CVE-2026-28983](https://nvd.nist.gov/vuln/detail/CVE-2026-28983) | LaunchServices | Type Confusion | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28936](https://nvd.nist.gov/vuln/detail/CVE-2026-28936) | CoreServices | Not Published | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-20663](https://nvd.nist.gov/vuln/detail/CVE-2026-20663) | LaunchServices | Unprotected Data | Installed Apps Exposure | 18.7.5, 26.3 |
| [CVE-2026-20627](https://nvd.nist.gov/vuln/detail/CVE-2026-20627) | CoreServices | Input Validation Error | Data Exposure | 26.3 |
| [CVE-2026-20617](https://nvd.nist.gov/vuln/detail/CVE-2026-20617) | CoreServices | Race Condition | Privilege Escalation | 26.3 |
| [CVE-2026-20615](https://nvd.nist.gov/vuln/detail/CVE-2026-20615) | CoreServices | File or Path Error | Privilege Escalation | 26.3 |
| [CVE-2025-43436](https://nvd.nist.gov/vuln/detail/CVE-2025-43436) | CoreServices | Permission Error | Installed Apps Exposure | 26.1 |
| [CVE-2025-43362](https://nvd.nist.gov/vuln/detail/CVE-2025-43362) | LaunchServices | Not Published | Camera, Microphone or Input Capture | 18.7, 26 |
| [CVE-2025-31191](https://nvd.nist.gov/vuln/detail/CVE-2025-31191) | CoreServices | Not Published | Data Exposure | 18.4 |
| [CVE-2025-24117](https://nvd.nist.gov/vuln/detail/CVE-2025-24117) | LaunchServices | Unprotected Data | Data Exposure | 17.7.4, 18.3 |
| [CVE-2024-54560](https://nvd.nist.gov/vuln/detail/CVE-2024-54560) | LaunchServices | Logic Error | Unauthorized Action | 18 |
| [CVE-2024-44122](https://nvd.nist.gov/vuln/detail/CVE-2024-44122) | LaunchServices | Logic Error | Sandbox Escape | 18 |
| [CVE-2024-23205](https://nvd.nist.gov/vuln/detail/CVE-2024-23205) | ExtensionKit | Unprotected Data | Data Exposure | 17.4 |
| [CVE-2023-40398](https://nvd.nist.gov/vuln/detail/CVE-2023-40398) | CoreServices | Not Published | Sandbox Escape | 16.4 |
| [CVE-2023-32371](https://nvd.nist.gov/vuln/detail/CVE-2023-32371) | Associated Domains | Not Published | Sandbox Escape | 16.5 |
| [CVE-2023-32352](https://nvd.nist.gov/vuln/detail/CVE-2023-32352) | LaunchServices | Logic Error | Security Check Bypass | 16.5 |
| [CVE-2023-28191](https://nvd.nist.gov/vuln/detail/CVE-2023-28191) | CoreServices | Unprotected Data | Privacy Permission Bypass | 16.5 |
| [CVE-2023-27943](https://nvd.nist.gov/vuln/detail/CVE-2023-27943) | LaunchServices | Not Published | Protection Not Applied | 16.4 |
| [CVE-2023-23525](https://nvd.nist.gov/vuln/detail/CVE-2023-23525) | LaunchServices | Not Published | Privilege Escalation | 16.4 |
| [CVE-2022-42859](https://nvd.nist.gov/vuln/detail/CVE-2022-42859) | CoreServices | Not Published | Privacy Permission Bypass | 16.2 |
| [CVE-2022-32838](https://nvd.nist.gov/vuln/detail/CVE-2022-32838) | PluginKit | Logic Error | File Access | 15.6 |
| [CVE-2022-26706](https://nvd.nist.gov/vuln/detail/CVE-2022-26706) | LaunchServices | Permission Error | Sandbox Escape | 15.5 |
| [CVE-2022-22663](https://nvd.nist.gov/vuln/detail/CVE-2022-22663) | CoreTypes | Permission Error | Security Check Bypass | 15.4 |
| [CVE-2021-30946](https://nvd.nist.gov/vuln/detail/CVE-2021-30946) | LaunchServices | Logic Error | Privacy Permission Bypass | 15.2 |

## Bluetooth, Core Bluetooth, CoreBluetooth - LE, AccessorySetupKit

Connects headphones, keyboards and other nearby devices without a cable.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-113970](https://nvd.nist.gov/vuln/detail/CVE-2026-113970) | Bluetooth | Use After Free | Memory Corruption | 18.7.12, 26.7.3, 27.2.1 |
| [CVE-2026-113925](https://nvd.nist.gov/vuln/detail/CVE-2026-113925) | Bluetooth | Type Confusion | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-113906](https://nvd.nist.gov/vuln/detail/CVE-2026-113906) | Bluetooth | Null Pointer Dereference | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112608](https://nvd.nist.gov/vuln/detail/CVE-2026-112608) | Core Bluetooth | Out-of-Bounds Read | Memory Disclosure | 27 |
| [CVE-2026-112566](https://nvd.nist.gov/vuln/detail/CVE-2026-112566) | Bluetooth | Null Pointer Dereference | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-86919](https://nvd.nist.gov/vuln/detail/CVE-2026-86919) | Core Bluetooth | Buffer Overflow | Code Execution | 26.7, 27 |
| [CVE-2026-84613](https://nvd.nist.gov/vuln/detail/CVE-2026-84613) | Bluetooth | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-84560](https://nvd.nist.gov/vuln/detail/CVE-2026-84560) | Bluetooth | Permission Error | Privacy Permission Bypass | 27 |
| [CVE-2026-84493](https://nvd.nist.gov/vuln/detail/CVE-2026-84493) | AccessorySetupKit | Authentication Error | Privacy Permission Bypass | 26.7.2, 27.2 |
| [CVE-2026-65414](https://nvd.nist.gov/vuln/detail/CVE-2026-65414) | Bluetooth | Out-of-Bounds Write | Code Execution | 26.7, 27 |
| [CVE-2026-20650](https://nvd.nist.gov/vuln/detail/CVE-2026-20650) | Bluetooth | Denial of Service | Crash or Denial of Service | 26.3 |
| [CVE-2025-43354](https://nvd.nist.gov/vuln/detail/CVE-2025-43354) | Bluetooth | Unprotected Data | Data Exposure | 26 |
| [CVE-2025-43303](https://nvd.nist.gov/vuln/detail/CVE-2025-43303) | Bluetooth | Unprotected Data | Data Exposure | 26 |
| [CVE-2025-31212](https://nvd.nist.gov/vuln/detail/CVE-2025-31212) | Core Bluetooth | Not Published | Data Exposure | 18.5 |
| [CVE-2024-44124](https://nvd.nist.gov/vuln/detail/CVE-2024-44124) | Core Bluetooth | Not Published | Security Check Bypass | 18 |
| [CVE-2024-23277](https://nvd.nist.gov/vuln/detail/CVE-2024-23277) | Bluetooth | Not Published | Unauthorized Action | 17.4 |
| [CVE-2024-23250](https://nvd.nist.gov/vuln/detail/CVE-2024-23250) | CoreBluetooth - LE | Permission Error | Camera, Microphone or Input Capture | 17.4 |
| [CVE-2023-45866](https://nvd.nist.gov/vuln/detail/CVE-2023-45866) | Bluetooth | Not Published | Unauthorized Action | 17.2 |
| [CVE-2023-42941](https://nvd.nist.gov/vuln/detail/CVE-2023-42941) | Bluetooth | Not Published | Crash or Denial of Service | 17.2 |
| [CVE-2023-35984](https://nvd.nist.gov/vuln/detail/CVE-2023-35984) | Bluetooth | Out-of-Bounds Write | Memory Corruption | 17 |
| [CVE-2023-23528](https://nvd.nist.gov/vuln/detail/CVE-2023-23528) | Core Bluetooth | Out-of-Bounds Read | Memory Disclosure | 16.4 |
| [CVE-2022-32946](https://nvd.nist.gov/vuln/detail/CVE-2022-32946) | Core Bluetooth | Permission Error | Camera, Microphone or Input Capture | 16.1 |
| [CVE-2022-32945](https://nvd.nist.gov/vuln/detail/CVE-2022-32945) | Core Bluetooth | Permission Error | Camera, Microphone or Input Capture | 16.1 |

## Mail, Mail Drafts, Exchange, Mail Search and others

Receives, sends and searches email.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112671](https://nvd.nist.gov/vuln/detail/CVE-2026-112671) | Mail | Denial of Service | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112500](https://nvd.nist.gov/vuln/detail/CVE-2026-112500) | Mail | Logic Error | Data Exposure | 27.2 |
| [CVE-2026-112414](https://nvd.nist.gov/vuln/detail/CVE-2026-112414) | Mail | Buffer Overflow | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-28929](https://nvd.nist.gov/vuln/detail/CVE-2026-28929) | Mail Drafts | Logic Error | Protection Not Applied | 18.7.9 |
| [CVE-2026-20692](https://nvd.nist.gov/vuln/detail/CVE-2026-20692) | Mail | Unprotected Data | Protection Not Applied | 26.4 |
| [CVE-2026-20673](https://nvd.nist.gov/vuln/detail/CVE-2026-20673) | Mail | Logic Error | Protection Not Applied | 18.7.5 |
| [CVE-2025-46311](https://nvd.nist.gov/vuln/detail/CVE-2025-46311) | Mail | User Interface Error | Data Exposure | 18.7.3, 26.2 |
| [CVE-2025-43496](https://nvd.nist.gov/vuln/detail/CVE-2025-43496) | Mail | Not Published | Protection Not Applied | 18.7.2, 26.1 |
| [CVE-2025-43494](https://nvd.nist.gov/vuln/detail/CVE-2025-43494) | Mail | Input Validation Error | Crash or Denial of Service | 18.7.2, 26.1 |
| [CVE-2025-43280](https://nvd.nist.gov/vuln/detail/CVE-2025-43280) | Mail Drafts | Not Published | Protection Not Applied | 18.6 |
| [CVE-2025-31276](https://nvd.nist.gov/vuln/detail/CVE-2025-31276) | Mail Drafts | Not Published | Protection Not Applied | 17.7.9, 18.6 |
| [CVE-2025-24225](https://nvd.nist.gov/vuln/detail/CVE-2025-24225) | Mail Addressing | Input Validation Error | Spoofing | 17.7.7, 18.5 |
| [CVE-2024-40791](https://nvd.nist.gov/vuln/detail/CVE-2024-40791) | Mail Accounts | Unprotected Data | Data Exposure | 17.7, 18 |
| [CVE-2024-23282](https://nvd.nist.gov/vuln/detail/CVE-2024-23282) | Mail | Not Published | Unauthorized Action | 16.7.8, 17.5 |
| [CVE-2024-23251](https://nvd.nist.gov/vuln/detail/CVE-2024-23251) | Mail | Authentication Error | Lock Screen or Physical Access | 16.7.8, 17.5 |
| [CVE-2024-23207](https://nvd.nist.gov/vuln/detail/CVE-2024-23207) | Mail Search | Unprotected Data | Data Exposure | 17.3 |
| [CVE-2023-40408](https://nvd.nist.gov/vuln/detail/CVE-2023-40408) | Mail Drafts | User Interface Error | Protection Not Applied | 16.7.2, 17.1 |
| [CVE-2023-23498](https://nvd.nist.gov/vuln/detail/CVE-2023-23498) | Mail Drafts | Logic Error | Other | 15.7.3, 16.3 |
| [CVE-2022-32928](https://nvd.nist.gov/vuln/detail/CVE-2022-32928) | Exchange | Logic Error | Network Interception | 16 |
| [CVE-2022-22658](https://nvd.nist.gov/vuln/detail/CVE-2022-22658) | Mail | Input Validation Error | Crash or Denial of Service | 16.0.3 |
| [CVE-2021-30998](https://nvd.nist.gov/vuln/detail/CVE-2021-30998) | Mail | Encryption Error | Data Exposure | 15.2 |
| [CVE-2021-30997](https://nvd.nist.gov/vuln/detail/CVE-2021-30997) | Mail | Encryption Error | Data Exposure | 15.2 |

## CoreGraphics, ColorSync, Image Processing, PDFKit and others

Draws and processes pictures, shapes, colors and PDF files.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-145398](https://nvd.nist.gov/vuln/detail/CVE-2026-145398) | CoreGraphics | Out-of-Bounds Read | Memory Disclosure | 27.3 |
| [CVE-2026-132459](https://nvd.nist.gov/vuln/detail/CVE-2026-132459) | ColorSync | Out-of-Bounds Write | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-114001](https://nvd.nist.gov/vuln/detail/CVE-2026-114001) | CoreGraphics | Integer Overflow | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-113954](https://nvd.nist.gov/vuln/detail/CVE-2026-113954) | CoreGraphics | Use After Free | Crash or Denial of Service | 27.2 |
| [CVE-2026-113950](https://nvd.nist.gov/vuln/detail/CVE-2026-113950) | CoreGraphics | Out-of-Bounds Write | Memory Corruption | 27.2 |
| [CVE-2026-86988](https://nvd.nist.gov/vuln/detail/CVE-2026-86988) | ColorSync | Not Published | Memory Disclosure | 27.2 |
| [CVE-2025-31209](https://nvd.nist.gov/vuln/detail/CVE-2025-31209) | CoreGraphics | Out-of-Bounds Read | Data Exposure | 17.7.7, 18.5 |
| [CVE-2025-31196](https://nvd.nist.gov/vuln/detail/CVE-2025-31196) | CoreGraphics | Out-of-Bounds Read | Memory Disclosure | 17.7.7, 18.4 |
| [CVE-2024-40799](https://nvd.nist.gov/vuln/detail/CVE-2024-40799) | CoreGraphics | Out-of-Bounds Read | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2024-23270](https://nvd.nist.gov/vuln/detail/CVE-2024-23270) | Image Processing | Memory Error | Kernel Code Execution | 17.4 |
| [CVE-2023-40438](https://nvd.nist.gov/vuln/detail/CVE-2023-40438) | Core Image | File or Path Error | Data Exposure | 16.7 |
| [CVE-2023-32385](https://nvd.nist.gov/vuln/detail/CVE-2023-32385) | PDFKit | Denial of Service | Crash or Denial of Service | 16.5 |
| [CVE-2023-27955](https://nvd.nist.gov/vuln/detail/CVE-2023-27955) | ColorSync | Not Published | File Access | 16.4 |
| [CVE-2022-32949](https://nvd.nist.gov/vuln/detail/CVE-2022-32949) | Image Processing | Not Published | Kernel Code Execution | 15.7.1 |
| [CVE-2022-32913](https://nvd.nist.gov/vuln/detail/CVE-2022-32913) | Image Processing | Permission Error | Data Exposure | 16 |
| [CVE-2022-22584](https://nvd.nist.gov/vuln/detail/CVE-2022-22584) | ColorSync | Memory Error | Code Execution | 15.3 |
| [CVE-2021-30942](https://nvd.nist.gov/vuln/detail/CVE-2021-30942) | ColorSync | Memory Error | Code Execution | 15.2 |
| [CVE-2021-30926](https://nvd.nist.gov/vuln/detail/CVE-2021-30926) | ColorSync | Memory Error | Code Execution | 15.2 |
| [CVE-2021-30919](https://nvd.nist.gov/vuln/detail/CVE-2021-30919) | CoreGraphics | Out-of-Bounds Write | Code Execution | 15.1 |
| [CVE-2021-30917](https://nvd.nist.gov/vuln/detail/CVE-2021-30917) | ColorSync | Memory Error | Code Execution | 15.1 |
| [CVE-2021-30894](https://nvd.nist.gov/vuln/detail/CVE-2021-30894) | Image Processing | Memory Error | Kernel Code Execution | 15.1 |

## IOMobileFrameBuffer, Display

Sends the finished picture to the screen.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2022-22587](https://nvd.nist.gov/vuln/detail/CVE-2022-22587) | IOMobileFrameBuffer | Memory Error | Kernel Code Execution | 15.3 |
| ⚠️ [CVE-2021-30983](https://nvd.nist.gov/vuln/detail/CVE-2021-30983) | IOMobileFrameBuffer | Buffer Overflow | Kernel Code Execution | 15.2 |
| ⚠️ [CVE-2021-30883](https://nvd.nist.gov/vuln/detail/CVE-2021-30883) | IOMobileFrameBuffer | Memory Error | Kernel Code Execution | 15.0.2 |
| [CVE-2026-112459](https://nvd.nist.gov/vuln/detail/CVE-2026-112459) | IOMobileFrameBuffer | Race Condition | Kernel Memory Access | 27.2 |
| [CVE-2026-65398](https://nvd.nist.gov/vuln/detail/CVE-2026-65398) | IOMobileFrameBuffer | Out-of-Bounds Access | Kernel Memory Access | 27 |
| [CVE-2026-64736](https://nvd.nist.gov/vuln/detail/CVE-2026-64736) | IOMobileFrameBuffer | Out-of-Bounds Access | Kernel Memory Access | 26.6.1 |
| [CVE-2025-24111](https://nvd.nist.gov/vuln/detail/CVE-2025-24111) | Display | Memory Error | Crash or Denial of Service | 17.7.7, 18.3 |
| [CVE-2024-54523](https://nvd.nist.gov/vuln/detail/CVE-2024-54523) | IOMobileFrameBuffer | Out-of-Bounds Access | Memory Corruption | 18.2 |
| [CVE-2024-54522](https://nvd.nist.gov/vuln/detail/CVE-2024-54522) | IOMobileFrameBuffer | Out-of-Bounds Access | Memory Corruption | 18.2 |
| [CVE-2024-54518](https://nvd.nist.gov/vuln/detail/CVE-2024-54518) | IOMobileFrameBuffer | Out-of-Bounds Access | Memory Corruption | 18.2 |
| [CVE-2024-54517](https://nvd.nist.gov/vuln/detail/CVE-2024-54517) | IOMobileFrameBuffer | Out-of-Bounds Access | Memory Corruption | 18.2 |
| [CVE-2024-44299](https://nvd.nist.gov/vuln/detail/CVE-2024-44299) | IOMobileFrameBuffer | Out-of-Bounds Access | Kernel Code Execution | 18.1 |
| [CVE-2024-44242](https://nvd.nist.gov/vuln/detail/CVE-2024-44242) | IOMobileFrameBuffer | Out-of-Bounds Access | Kernel Code Execution | 18.1 |
| [CVE-2024-44241](https://nvd.nist.gov/vuln/detail/CVE-2024-44241) | IOMobileFrameBuffer | Out-of-Bounds Access | Kernel Code Execution | 18.1 |
| [CVE-2024-44238](https://nvd.nist.gov/vuln/detail/CVE-2024-44238) | IOMobileFrameBuffer | Out-of-Bounds Access | Memory Corruption | 18.1 |
| [CVE-2022-46690](https://nvd.nist.gov/vuln/detail/CVE-2022-46690) | IOMobileFrameBuffer | Out-of-Bounds Write | Kernel Code Execution | 16.2 |
| [CVE-2022-26768](https://nvd.nist.gov/vuln/detail/CVE-2022-26768) | IOMobileFrameBuffer | Memory Error | Kernel Code Execution | 15.6 |
| [CVE-2021-30996](https://nvd.nist.gov/vuln/detail/CVE-2021-30996) | IOMobileFrameBuffer | Race Condition | Kernel Code Execution | 15.2 |
| [CVE-2021-30991](https://nvd.nist.gov/vuln/detail/CVE-2021-30991) | IOMobileFrameBuffer | Out-of-Bounds Read | Kernel Code Execution | 15.2 |
| [CVE-2021-30985](https://nvd.nist.gov/vuln/detail/CVE-2021-30985) | IOMobileFrameBuffer | Out-of-Bounds Write | Kernel Code Execution | 15.2 |

## JavaScript Engine

Runs the scripts that make websites interactive.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2025-31277](https://nvd.nist.gov/vuln/detail/CVE-2025-31277) † | Memory Error | Memory Corruption | 18.6 |
| ⚠️ [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) † | Use After Free | Memory Corruption | 15.8.7, 16.6 |
| ⚠️ [CVE-2023-28205](https://nvd.nist.gov/vuln/detail/CVE-2023-28205) † | Use After Free | Code Execution | 15.7.5, 16.4.1 |
| ⚠️ [CVE-2022-32893](https://nvd.nist.gov/vuln/detail/CVE-2022-32893) † | Out-of-Bounds Write | Code Execution | 15.6.1 |
| [CVE-2026-145407](https://nvd.nist.gov/vuln/detail/CVE-2026-145407) | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 |
| [CVE-2026-132517](https://nvd.nist.gov/vuln/detail/CVE-2026-132517) † | Type Confusion | Memory Corruption | 27.3 |
| [CVE-2026-132515](https://nvd.nist.gov/vuln/detail/CVE-2026-132515) † | Buffer Overflow | Memory Corruption | 27.3 |
| [CVE-2026-84635](https://nvd.nist.gov/vuln/detail/CVE-2026-84635) | Logic Error | Crash or Denial of Service | 27 |
| [CVE-2026-65337](https://nvd.nist.gov/vuln/detail/CVE-2026-65337) | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-64784](https://nvd.nist.gov/vuln/detail/CVE-2026-64784) | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-64757](https://nvd.nist.gov/vuln/detail/CVE-2026-64757) | Memory Error | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-28902](https://nvd.nist.gov/vuln/detail/CVE-2026-28902) | Memory Error | Crash or Denial of Service | 26.5 |
| [CVE-2026-28857](https://nvd.nist.gov/vuln/detail/CVE-2026-28857) | Memory Error | Crash or Denial of Service | 26.4 |
| [CVE-2026-20608](https://nvd.nist.gov/vuln/detail/CVE-2026-20608) | Not Published | Crash or Denial of Service | 18.7.5, 26.3 |
| [CVE-2025-43429](https://nvd.nist.gov/vuln/detail/CVE-2025-43429) | Buffer Overflow | Crash or Denial of Service | 18.7.2, 26.1 |
| [CVE-2025-43427](https://nvd.nist.gov/vuln/detail/CVE-2025-43427) | Not Published | Crash or Denial of Service | 26.1 |
| [CVE-2025-31273](https://nvd.nist.gov/vuln/detail/CVE-2025-31273) † | Memory Error | Memory Corruption | 18.6 |
| [CVE-2025-31223](https://nvd.nist.gov/vuln/detail/CVE-2025-31223) † | Not Published | Memory Corruption | 18.5 |
| [CVE-2023-38600](https://nvd.nist.gov/vuln/detail/CVE-2023-38600) † | Not Published | Code Execution | 16.6 |
| [CVE-2022-46700](https://nvd.nist.gov/vuln/detail/CVE-2022-46700) † | Memory Error | Code Execution | 15.7.2, 16.2 |

## libxpc, Libnotify, XPC

Carries messages between apps and system services.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-84617](https://nvd.nist.gov/vuln/detail/CVE-2026-84617) | XPC | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-64739](https://nvd.nist.gov/vuln/detail/CVE-2026-64739) | Libnotify | Out-of-Bounds Write | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-28882](https://nvd.nist.gov/vuln/detail/CVE-2026-28882) | libxpc | Not Published | Installed Apps Exposure | 18.7.9, 26.4 |
| [CVE-2026-20667](https://nvd.nist.gov/vuln/detail/CVE-2026-20667) | libxpc | Logic Error | Sandbox Escape | 26.3 |
| [CVE-2025-43413](https://nvd.nist.gov/vuln/detail/CVE-2025-43413) | libxpc | Permission Error | Data Exposure | 26.1 |
| [CVE-2025-31182](https://nvd.nist.gov/vuln/detail/CVE-2025-31182) | libxpc | File or Path Error | File Access | 18.4 |
| [CVE-2025-24238](https://nvd.nist.gov/vuln/detail/CVE-2025-24238) | libxpc | Logic Error | Privilege Escalation | 18.4 |
| [CVE-2025-24178](https://nvd.nist.gov/vuln/detail/CVE-2025-24178) | libxpc | Not Published | Sandbox Escape | 17.7.6, 18.4 |
| [CVE-2025-24091](https://nvd.nist.gov/vuln/detail/CVE-2025-24091) | Libnotify | Permission Error | Crash or Denial of Service | 17.7.3, 18.3 |
| [CVE-2024-54514](https://nvd.nist.gov/vuln/detail/CVE-2024-54514) | libxpc | Not Published | Sandbox Escape | 18.2 |
| [CVE-2024-44225](https://nvd.nist.gov/vuln/detail/CVE-2024-44225) | libxpc | Logic Error | Privilege Escalation | 17.7.3, 18.2 |
| [CVE-2024-40805](https://nvd.nist.gov/vuln/detail/CVE-2024-40805) | libxpc | Permission Error | Privacy Permission Bypass | 17.6 |
| [CVE-2024-23278](https://nvd.nist.gov/vuln/detail/CVE-2024-23278) | libxpc | Not Published | Sandbox Escape | 16.7.6, 17.4 |
| [CVE-2024-23201](https://nvd.nist.gov/vuln/detail/CVE-2024-23201) | libxpc | Permission Error | Crash or Denial of Service | 17.3 |
| [CVE-2024-0258](https://nvd.nist.gov/vuln/detail/CVE-2024-0258) | libxpc | Memory Error | Sandbox Escape | 17.4 |
| [CVE-2023-42942](https://nvd.nist.gov/vuln/detail/CVE-2023-42942) | libxpc | File or Path Error | Privilege Escalation | 16.7.2, 17.1 |
| [CVE-2023-41073](https://nvd.nist.gov/vuln/detail/CVE-2023-41073) | libxpc | Permission Error | Data Exposure | 16.7, 17 |
| [CVE-2023-40454](https://nvd.nist.gov/vuln/detail/CVE-2023-40454) | libxpc | Permission Error | File Access | 16.7, 17 |
| [CVE-2023-38593](https://nvd.nist.gov/vuln/detail/CVE-2023-38593) | libxpc | Logic Error | Crash or Denial of Service | 15.7.8, 16.6 |
| [CVE-2023-38565](https://nvd.nist.gov/vuln/detail/CVE-2023-38565) | libxpc | File or Path Error | Privilege Escalation | 15.7.8, 16.6 |

## Status Bar, Focus, FrontBoard, Notifications and others

Shows the Home Screen, Lock Screen, widgets, notifications and Control Center.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132523](https://nvd.nist.gov/vuln/detail/CVE-2026-132523) | FrontBoard | Permission Error | Data Exposure | 27.3 |
| [CVE-2026-112646](https://nvd.nist.gov/vuln/detail/CVE-2026-112646) | SpringBoard | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-86892](https://nvd.nist.gov/vuln/detail/CVE-2026-86892) | SpringBoard | Permission Error | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-64742](https://nvd.nist.gov/vuln/detail/CVE-2026-64742) | FrontBoard | Encryption Error | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-28965](https://nvd.nist.gov/vuln/detail/CVE-2026-28965) | WidgetKit | Unprotected Data | Lock Screen or Physical Access | 26.5 |
| [CVE-2026-28957](https://nvd.nist.gov/vuln/detail/CVE-2026-28957) | Status Bar | Permission Error | Camera, Microphone or Input Capture | 18.7.9, 26.5 |
| [CVE-2026-28950](https://nvd.nist.gov/vuln/detail/CVE-2026-28950) | Notification Services | Unprotected Data | Data Exposure | 15.8.8, 16.7.16, 17.7.11, 18.7.8, 26.4.2 |
| [CVE-2026-20668](https://nvd.nist.gov/vuln/detail/CVE-2026-20668) | Focus | Unprotected Data | Data Exposure | 18.7.7, 26.3 |
| [CVE-2025-43460](https://nvd.nist.gov/vuln/detail/CVE-2025-43460) | Status Bar | Logic Error | Lock Screen or Physical Access | 26.1 |
| [CVE-2025-43350](https://nvd.nist.gov/vuln/detail/CVE-2025-43350) | Control Center | Permission Error | Lock Screen or Physical Access | 26.1 |
| [CVE-2025-43309](https://nvd.nist.gov/vuln/detail/CVE-2025-43309) | Notifications | Logic Error | Lock Screen or Physical Access | 26 |
| [CVE-2025-31207](https://nvd.nist.gov/vuln/detail/CVE-2025-31207) | FrontBoard | Logic Error | Installed Apps Exposure | 18.5 |
| [CVE-2025-30439](https://nvd.nist.gov/vuln/detail/CVE-2025-30439) | Focus | Not Published | Lock Screen or Physical Access | 18.4 |
| [CVE-2025-24283](https://nvd.nist.gov/vuln/detail/CVE-2025-24283) | Focus | Unprotected Data | Data Exposure | 18.4 |
| [CVE-2024-54556](https://nvd.nist.gov/vuln/detail/CVE-2024-54556) | WidgetKit | Not Published | Lock Screen or Physical Access | 18.1 |
| [CVE-2024-40839](https://nvd.nist.gov/vuln/detail/CVE-2024-40839) | Status Bar | Not Published | Lock Screen or Physical Access | 17.5 |
| [CVE-2024-27869](https://nvd.nist.gov/vuln/detail/CVE-2024-27869) | Control Center | Not Published | Camera, Microphone or Input Capture | 18 |
| [CVE-2023-40445](https://nvd.nist.gov/vuln/detail/CVE-2023-40445) | Status Bar | User Interface Error | Protection Not Applied | 17.1 |
| [CVE-2022-32879](https://nvd.nist.gov/vuln/detail/CVE-2022-32879) | Notifications | Logic Error | Lock Screen or Physical Access | 15.7, 16 |

## Multi-Touch, IOHIDFamily, BackBoardServices

Receives touches, button presses and input from keyboards and trackpads.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-145401](https://nvd.nist.gov/vuln/detail/CVE-2026-145401) | BackBoardServices | Logic Error | Camera, Microphone or Input Capture | 27.3 |
| [CVE-2026-113927](https://nvd.nist.gov/vuln/detail/CVE-2026-113927) | IOHIDFamily | Unprotected Data | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-112515](https://nvd.nist.gov/vuln/detail/CVE-2026-112515) | IOHIDFamily | Out-of-Bounds Read | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-65367](https://nvd.nist.gov/vuln/detail/CVE-2026-65367) | Multi-Touch | Null Pointer Dereference | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28992](https://nvd.nist.gov/vuln/detail/CVE-2026-28992) | IOHIDFamily | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28943](https://nvd.nist.gov/vuln/detail/CVE-2026-28943) | IOHIDFamily | Unprotected Data | Kernel Memory Access | 18.7.9, 26.5 |
| [CVE-2025-46305](https://nvd.nist.gov/vuln/detail/CVE-2025-46305) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-46304](https://nvd.nist.gov/vuln/detail/CVE-2025-46304) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-46303](https://nvd.nist.gov/vuln/detail/CVE-2025-46303) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-46302](https://nvd.nist.gov/vuln/detail/CVE-2025-46302) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-46301](https://nvd.nist.gov/vuln/detail/CVE-2025-46301) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-46300](https://nvd.nist.gov/vuln/detail/CVE-2025-46300) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-43533](https://nvd.nist.gov/vuln/detail/CVE-2025-43533) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 18.7.5, 26.2 |
| [CVE-2025-43424](https://nvd.nist.gov/vuln/detail/CVE-2025-43424) | Multi-Touch | Out-of-Bounds Access | Crash or Denial of Service | 26.1 |
| [CVE-2025-43302](https://nvd.nist.gov/vuln/detail/CVE-2025-43302) | IOHIDFamily | Out-of-Bounds Write | Crash or Denial of Service | 18.7, 26 |
| [CVE-2024-27799](https://nvd.nist.gov/vuln/detail/CVE-2024-27799) | IOHIDFamily | Permission Error | Camera, Microphone or Input Capture | 16.7.8 |
| [CVE-2022-42864](https://nvd.nist.gov/vuln/detail/CVE-2022-42864) | IOHIDFamily | Race Condition | Kernel Code Execution | 15.7.2, 16.2 |
| [CVE-2022-42820](https://nvd.nist.gov/vuln/detail/CVE-2022-42820) | IOHIDFamily | Memory Error | Code Execution | 16.1 |
| [CVE-2022-32814](https://nvd.nist.gov/vuln/detail/CVE-2022-32814) | Multi-Touch | Type Confusion | Kernel Code Execution | 15.6 |

## AirPlay, Sidecar, CarPlay

Shows and plays content on other screens and speakers, such as a TV.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-113968](https://nvd.nist.gov/vuln/detail/CVE-2026-113968) | AirPlay | Logic Error | Security Check Bypass | 18.7.12, 26.7.3, 27.2.1 |
| [CVE-2025-31202](https://nvd.nist.gov/vuln/detail/CVE-2025-31202) | AirPlay | Null Pointer Dereference | Crash or Denial of Service | 18.4 |
| [CVE-2025-31197](https://nvd.nist.gov/vuln/detail/CVE-2025-31197) | AirPlay | Not Published | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2025-30445](https://nvd.nist.gov/vuln/detail/CVE-2025-30445) | AirPlay | Type Confusion | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2025-24271](https://nvd.nist.gov/vuln/detail/CVE-2025-24271) | AirPlay | Permission Error | Security Check Bypass | 17.7.6, 18.4 |
| [CVE-2025-24270](https://nvd.nist.gov/vuln/detail/CVE-2025-24270) | AirPlay | Not Published | Data Exposure | 17.7.6, 18.4 |
| [CVE-2025-24252](https://nvd.nist.gov/vuln/detail/CVE-2025-24252) | AirPlay | Use After Free | Memory Corruption | 17.7.6, 18.4 |
| [CVE-2025-24251](https://nvd.nist.gov/vuln/detail/CVE-2025-24251) | AirPlay | Not Published | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2025-24206](https://nvd.nist.gov/vuln/detail/CVE-2025-24206) | AirPlay | Authentication Error | Security Check Bypass | 17.7.6, 18.4 |
| [CVE-2025-24179](https://nvd.nist.gov/vuln/detail/CVE-2025-24179) | AirPlay | Null Pointer Dereference | Crash or Denial of Service | 17.7.6, 18.3 |
| [CVE-2025-24177](https://nvd.nist.gov/vuln/detail/CVE-2025-24177) | AirPlay | Null Pointer Dereference | Crash or Denial of Service | 17.7.6, 18.3 |
| [CVE-2025-24137](https://nvd.nist.gov/vuln/detail/CVE-2025-24137) | AirPlay | Type Confusion | Memory Corruption | 17.7.4, 18.3 |
| [CVE-2025-24131](https://nvd.nist.gov/vuln/detail/CVE-2025-24131) | AirPlay | Memory Error | Crash or Denial of Service | 17.7.6, 18.3 |
| [CVE-2025-24129](https://nvd.nist.gov/vuln/detail/CVE-2025-24129) | AirPlay | Type Confusion | Crash or Denial of Service | 18.3 |
| [CVE-2025-24126](https://nvd.nist.gov/vuln/detail/CVE-2025-24126) | AirPlay | Input Validation Error | Memory Corruption | 18.3 |
| [CVE-2024-44145](https://nvd.nist.gov/vuln/detail/CVE-2024-44145) | Sidecar | Not Published | Lock Screen or Physical Access | 18 |
| [CVE-2023-23494](https://nvd.nist.gov/vuln/detail/CVE-2023-23494) | CarPlay | Buffer Overflow | Crash or Denial of Service | 16.4 |
| [CVE-2022-42790](https://nvd.nist.gov/vuln/detail/CVE-2022-42790) | Sidecar | Logic Error | Lock Screen or Physical Access | 15.7, 16 |

## AppleMobileFileIntegrity

Checks the signature of apps and code before they run.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132369](https://nvd.nist.gov/vuln/detail/CVE-2026-132369) | Logic Error | Privilege Escalation | 27.3 |
| [CVE-2025-43379](https://nvd.nist.gov/vuln/detail/CVE-2025-43379) | File or Path Error | Data Exposure | 26.1 |
| [CVE-2025-43317](https://nvd.nist.gov/vuln/detail/CVE-2025-43317) | Permission Error | Data Exposure | 26 |
| [CVE-2024-54527](https://nvd.nist.gov/vuln/detail/CVE-2024-54527) | Not Published | Data Exposure | 18.2 |
| [CVE-2024-54526](https://nvd.nist.gov/vuln/detail/CVE-2024-54526) | Not Published | Data Exposure | 18.2 |
| [CVE-2024-40774](https://nvd.nist.gov/vuln/detail/CVE-2024-40774) | Signature Check Error | Privacy Permission Bypass | 17.6 |
| [CVE-2024-27816](https://nvd.nist.gov/vuln/detail/CVE-2024-27816) | Logic Error | Data Exposure | 17.5 |
| [CVE-2024-23288](https://nvd.nist.gov/vuln/detail/CVE-2024-23288) | Not Published | Privilege Escalation | 17.4 |
| [CVE-2023-42872](https://nvd.nist.gov/vuln/detail/CVE-2023-42872) | Permission Error | Data Exposure | 17 |
| [CVE-2023-32438](https://nvd.nist.gov/vuln/detail/CVE-2023-32438) | Permission Error | Privacy Permission Bypass | 16.3 |
| [CVE-2023-32411](https://nvd.nist.gov/vuln/detail/CVE-2023-32411) | Permission Error | Privacy Permission Bypass | 16.5 |
| [CVE-2023-27931](https://nvd.nist.gov/vuln/detail/CVE-2023-27931) | Not Published | Data Exposure | 16.4 |
| [CVE-2023-23527](https://nvd.nist.gov/vuln/detail/CVE-2023-23527) | Not Published | File Access | 16.4 |
| [CVE-2023-23499](https://nvd.nist.gov/vuln/detail/CVE-2023-23499) | Not Published | Data Exposure | 16.3 |
| [CVE-2022-42865](https://nvd.nist.gov/vuln/detail/CVE-2022-42865) | Not Published | Privacy Permission Bypass | 16.2 |
| [CVE-2022-42825](https://nvd.nist.gov/vuln/detail/CVE-2022-42825) | Permission Error | File Access | 16.1 |
| [CVE-2022-32877](https://nvd.nist.gov/vuln/detail/CVE-2022-32877) | Permission Error | Data Exposure | 16 |
| [CVE-2022-32826](https://nvd.nist.gov/vuln/detail/CVE-2022-32826) | Permission Error | Privilege Escalation | 15.6 |

## App Store, iTunes, iTunes Store, StoreKit and others

Handles purchase, download and copy protection of apps, music and films.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132404](https://nvd.nist.gov/vuln/detail/CVE-2026-132404) | App Store | Permission Error | Other | 26.7.4, 27.3 |
| [CVE-2026-132385](https://nvd.nist.gov/vuln/detail/CVE-2026-132385) | App Store | Input Validation Error | Data Exposure | 27.3 |
| [CVE-2026-113914](https://nvd.nist.gov/vuln/detail/CVE-2026-113914) | App Store | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112690](https://nvd.nist.gov/vuln/detail/CVE-2026-112690) | App Store | Input Validation Error | Web Sandbox Escape | 26.7.2, 27.2 |
| [CVE-2026-86888](https://nvd.nist.gov/vuln/detail/CVE-2026-86888) | App Store | Permission Error | Data Exposure | 27 |
| [CVE-2026-43801](https://nvd.nist.gov/vuln/detail/CVE-2026-43801) | App Store | Not Published | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-20641](https://nvd.nist.gov/vuln/detail/CVE-2026-20641) | StoreKit | Unprotected Data | Installed Apps Exposure | 18.7.5, 26.3 |
| [CVE-2025-46288](https://nvd.nist.gov/vuln/detail/CVE-2025-46288) | App Store | Permission Error | Data Exposure | 26.2 |
| [CVE-2025-43534](https://nvd.nist.gov/vuln/detail/CVE-2025-43534) | iTunes Store | File or Path Error | Lock Screen or Physical Access | 18.7.7, 26.2 |
| [CVE-2025-31242](https://nvd.nist.gov/vuln/detail/CVE-2025-31242) | StoreKit | Unprotected Data | Data Exposure | 17.7.7, 18.5 |
| [CVE-2024-40867](https://nvd.nist.gov/vuln/detail/CVE-2024-40867) | iTunes | Input Validation Error | Web Sandbox Escape | 18.1 |
| [CVE-2024-27852](https://nvd.nist.gov/vuln/detail/CVE-2024-27852) | MarketplaceKit | Unprotected Data | Cross-Site Access or Script Injection | 17.5 |
| [CVE-2023-42928](https://nvd.nist.gov/vuln/detail/CVE-2023-42928) | FairPlay | Out-of-Bounds Access | Privilege Escalation | 17.1 |
| [CVE-2023-42830](https://nvd.nist.gov/vuln/detail/CVE-2023-42830) | App Store | Unprotected Data | Data Exposure | 16.4 |
| [CVE-2023-40448](https://nvd.nist.gov/vuln/detail/CVE-2023-40448) | App Store | Not Published | Web Sandbox Escape | 16.7, 17 |
| [CVE-2023-40423](https://nvd.nist.gov/vuln/detail/CVE-2023-40423) | IOTextEncryptionFamily | Memory Error | Kernel Code Execution | 16.7.2, 17.1 |
| [CVE-2022-42837](https://nvd.nist.gov/vuln/detail/CVE-2022-42837) | iTunes Store | Input Validation Error | Code Execution | 15.7.2, 16.2 |
| [CVE-2022-22653](https://nvd.nist.gov/vuln/detail/CVE-2022-22653) | iTunes | Logic Error | Data Exposure | 15.4 |

## FaceTime, Call History, Phone, CallKit and others

Handles phone calls, FaceTime calls and the list of recent calls.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132510](https://nvd.nist.gov/vuln/detail/CVE-2026-132510) | FaceTime | Permission Error | Data Exposure | 27.3 |
| [CVE-2026-132466](https://nvd.nist.gov/vuln/detail/CVE-2026-132466) | FaceTime | Out-of-Bounds Write | Sandbox Escape | 26.7.4, 27.3 |
| [CVE-2026-28894](https://nvd.nist.gov/vuln/detail/CVE-2026-28894) | Calling Framework | Denial of Service | Crash or Denial of Service | 18.7.9, 26.4 |
| [CVE-2026-20638](https://nvd.nist.gov/vuln/detail/CVE-2026-20638) | Call History | Logic Error | Data Exposure | 26.3 |
| [CVE-2025-46287](https://nvd.nist.gov/vuln/detail/CVE-2025-46287) | Call History | User Interface Error | Spoofing | 18.7.3, 26.2 |
| [CVE-2025-43542](https://nvd.nist.gov/vuln/detail/CVE-2025-43542) | FaceTime | Not Published | Data Exposure | 18.7.3, 26.2 |
| [CVE-2025-43357](https://nvd.nist.gov/vuln/detail/CVE-2025-43357) | Call History | Unprotected Data | Data Exposure | 18.7, 26 |
| [CVE-2025-31253](https://nvd.nist.gov/vuln/detail/CVE-2025-31253) | FaceTime | Not Published | Camera, Microphone or Input Capture | 18.5 |
| [CVE-2025-31225](https://nvd.nist.gov/vuln/detail/CVE-2025-31225) | Call History | Unprotected Data | Data Exposure | 18.5 |
| [CVE-2025-31210](https://nvd.nist.gov/vuln/detail/CVE-2025-31210) | FaceTime | User Interface Error | Crash or Denial of Service | 17.7.7, 18.5 |
| [CVE-2023-42962](https://nvd.nist.gov/vuln/detail/CVE-2023-42962) | CallKit | Not Published | Crash or Denial of Service | 16.7.3, 17.2 |
| [CVE-2022-32935](https://nvd.nist.gov/vuln/detail/CVE-2022-32935) | FaceTime | Lock Screen Error | Lock Screen or Physical Access | 15.7.1, 16.1 |
| [CVE-2022-32781](https://nvd.nist.gov/vuln/detail/CVE-2022-32781) | FaceTime | Not Published | Data Exposure | 15.5 |
| [CVE-2022-22643](https://nvd.nist.gov/vuln/detail/CVE-2022-22643) | FaceTime | Not Published | Camera, Microphone or Input Capture | 15.4, 16 |
| [CVE-2022-22642](https://nvd.nist.gov/vuln/detail/CVE-2022-22642) | FaceTime | Not Published | Lock Screen or Physical Access | 15.4 |
| [CVE-2022-22618](https://nvd.nist.gov/vuln/detail/CVE-2022-22618) | Phone | Not Published | Lock Screen or Physical Access | 15.4 |
| [CVE-2021-30992](https://nvd.nist.gov/vuln/detail/CVE-2021-30992) | FaceTime | Unprotected Data | Data Exposure | 15.2 |
| [CVE-2021-30956](https://nvd.nist.gov/vuln/detail/CVE-2021-30956) | FaceTime | Lock Screen Error | Lock Screen or Physical Access | 15.2 |

## IOKit, MobileAccessoryUpdater, DriverKit, IOUSBDeviceFamily and others

Connects iOS with the hardware and with accessories, for example over USB.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132555](https://nvd.nist.gov/vuln/detail/CVE-2026-132555) | IOThunderboltFamily | Use After Free | Crash or Denial of Service | 27.3 |
| [CVE-2026-132539](https://nvd.nist.gov/vuln/detail/CVE-2026-132539) | CoreIO | Out-of-Bounds Read | Kernel Memory Access | 27.3 |
| [CVE-2026-132467](https://nvd.nist.gov/vuln/detail/CVE-2026-132467) | CoreAccessories | Buffer Overflow | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-112564](https://nvd.nist.gov/vuln/detail/CVE-2026-112564) | IOKit | Permission Error | Data Exposure | 26.7.4, 27.2 |
| [CVE-2026-112479](https://nvd.nist.gov/vuln/detail/CVE-2026-112479) | USB | Out-of-Bounds Read | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-86924](https://nvd.nist.gov/vuln/detail/CVE-2026-86924) | MobileAccessoryUpdater | Memory Error | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-65385](https://nvd.nist.gov/vuln/detail/CVE-2026-65385) | IOKit | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-43807](https://nvd.nist.gov/vuln/detail/CVE-2026-43807) | MobileAccessoryUpdater | Buffer Overflow | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2026-43805](https://nvd.nist.gov/vuln/detail/CVE-2026-43805) | IOKit | Race Condition | Kernel Memory Access | 26.6 |
| [CVE-2026-43753](https://nvd.nist.gov/vuln/detail/CVE-2026-43753) | DriverKit | Out-of-Bounds Read | Lock Screen or Physical Access | 26.6 |
| [CVE-2026-28969](https://nvd.nist.gov/vuln/detail/CVE-2026-28969) | IOKit | Use After Free | Crash or Denial of Service | 18.7.9, 26.5, 27 |
| [CVE-2025-31255](https://nvd.nist.gov/vuln/detail/CVE-2025-31255) | IOKit | Permission Error | Data Exposure | 26 |
| [CVE-2023-42974](https://nvd.nist.gov/vuln/detail/CVE-2023-42974) | IOUSBDeviceFamily | Race Condition | Kernel Code Execution | 16.7.3, 17.2 |
| [CVE-2022-42806](https://nvd.nist.gov/vuln/detail/CVE-2022-42806) | IOKit | Race Condition | Kernel Code Execution | 16.1 |
| [CVE-2022-32865](https://nvd.nist.gov/vuln/detail/CVE-2022-32865) | DriverKit | Memory Error | Kernel Code Execution | 16 |
| [CVE-2022-26763](https://nvd.nist.gov/vuln/detail/CVE-2022-26763) | DriverKit | Out-of-Bounds Access | Privilege Escalation | 15.5 |
| [CVE-2022-26701](https://nvd.nist.gov/vuln/detail/CVE-2022-26701) | IOKit | Race Condition | Kernel Code Execution | 15.5 |
| [CVE-2022-22672](https://nvd.nist.gov/vuln/detail/CVE-2022-22672) | MobileAccessoryUpdater | Memory Error | Kernel Code Execution | 15.4 |

## Telephony, Baseband, Cellular, CommCenter

Connects to the mobile network for calls, messages and data.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132471](https://nvd.nist.gov/vuln/detail/CVE-2026-132471) | Telephony | Denial of Service | Crash or Denial of Service | 27.3 |
| [CVE-2026-86977](https://nvd.nist.gov/vuln/detail/CVE-2026-86977) | Telephony | Permission Error | Unauthorized Action | 27 |
| [CVE-2026-86963](https://nvd.nist.gov/vuln/detail/CVE-2026-86963) | Baseband | Denial of Service | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-86885](https://nvd.nist.gov/vuln/detail/CVE-2026-86885) | Baseband | Input Validation Error | Crash or Denial of Service | 27 |
| [CVE-2026-86879](https://nvd.nist.gov/vuln/detail/CVE-2026-86879) | Baseband | Denial of Service | Crash or Denial of Service | 27 |
| [CVE-2026-65329](https://nvd.nist.gov/vuln/detail/CVE-2026-65329) | Telephony | Authentication Error | Network Interception | 26.6.1, 27 |
| [CVE-2026-28967](https://nvd.nist.gov/vuln/detail/CVE-2026-28967) | Telephony | Denial of Service | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2026-28875](https://nvd.nist.gov/vuln/detail/CVE-2026-28875) | Baseband | Buffer Overflow | Crash or Denial of Service | 26.4 |
| [CVE-2026-28874](https://nvd.nist.gov/vuln/detail/CVE-2026-28874) | Baseband | Not Published | Crash or Denial of Service | 26.4 |
| [CVE-2026-28858](https://nvd.nist.gov/vuln/detail/CVE-2026-28858) | Telephony | Buffer Overflow | Kernel Memory Access | 26.4 |
| [CVE-2025-46292](https://nvd.nist.gov/vuln/detail/CVE-2025-46292) | Telephony | Permission Error | Data Exposure | 18.7.3, 26.2 |
| [CVE-2025-31214](https://nvd.nist.gov/vuln/detail/CVE-2025-31214) | Baseband | Not Published | Network Interception | 18.5 |
| [CVE-2024-27874](https://nvd.nist.gov/vuln/detail/CVE-2024-27874) | Cellular | Not Published | Crash or Denial of Service | 18 |
| [CVE-2023-32419](https://nvd.nist.gov/vuln/detail/CVE-2023-32419) | Cellular | Out-of-Bounds Access | Code Execution | 16.5 |
| [CVE-2023-32412](https://nvd.nist.gov/vuln/detail/CVE-2023-32412) | Telephony | Use After Free | Code Execution | 15.7.6, 16.5 |
| [CVE-2023-27936](https://nvd.nist.gov/vuln/detail/CVE-2023-27936) | CommCenter | Out-of-Bounds Write | Kernel Memory Access | 15.7.4 |
| [CVE-2022-22652](https://nvd.nist.gov/vuln/detail/CVE-2022-22652) | Cellular | Lock Screen Error | Lock Screen or Physical Access | 15.4 |

## iCloud, CloudKit, iCloud Photo Library, iCloud Document Sharing

Stores data in iCloud and syncs it between devices.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132443](https://nvd.nist.gov/vuln/detail/CVE-2026-132443) | iCloud | Not Published | Data Exposure | 27.3 |
| [CVE-2026-112701](https://nvd.nist.gov/vuln/detail/CVE-2026-112701) | CloudKit | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-86895](https://nvd.nist.gov/vuln/detail/CVE-2026-86895) | CloudKit | Unprotected Data | Data Exposure | 27 |
| [CVE-2026-86893](https://nvd.nist.gov/vuln/detail/CVE-2026-86893) | CloudKit | Permission Error | Data Exposure | 27 |
| [CVE-2026-84606](https://nvd.nist.gov/vuln/detail/CVE-2026-84606) | iCloud | Unprotected Data | Data Exposure | 27 |
| [CVE-2026-28880](https://nvd.nist.gov/vuln/detail/CVE-2026-28880) | iCloud | Permission Error | Installed Apps Exposure | 18.7.7, 26.4 |
| [CVE-2026-28833](https://nvd.nist.gov/vuln/detail/CVE-2026-28833) | iCloud | Permission Error | Installed Apps Exposure | 26.4 |
| [CVE-2025-43448](https://nvd.nist.gov/vuln/detail/CVE-2025-43448) | CloudKit | File or Path Error | Sandbox Escape | 18.7.2, 26.1 |
| [CVE-2025-43323](https://nvd.nist.gov/vuln/detail/CVE-2025-43323) | CloudKit | Permission Error | Data Exposure | 26 |
| [CVE-2025-30448](https://nvd.nist.gov/vuln/detail/CVE-2025-30448) | iCloud Document Sharing | Permission Error | Security Check Bypass | 17.7.7, 18.5 |
| [CVE-2025-24215](https://nvd.nist.gov/vuln/detail/CVE-2025-24215) | CloudKit | Not Published | Data Exposure | 17.7.6 |
| [CVE-2023-40434](https://nvd.nist.gov/vuln/detail/CVE-2023-40434) | iCloud Photo Library | Permission Error | Data Exposure | 17 |
| [CVE-2023-23526](https://nvd.nist.gov/vuln/detail/CVE-2023-23526) | iCloud | Signature Check Error | Security Check Bypass | 16.4 |
| [CVE-2022-46710](https://nvd.nist.gov/vuln/detail/CVE-2022-46710) | iCloud Photo Library | Logic Error | Data Exposure | 16.2 |
| [CVE-2022-32849](https://nvd.nist.gov/vuln/detail/CVE-2022-32849) | iCloud Photo Library | Unprotected Data | Data Exposure | 15.6 |
| [CVE-2022-22585](https://nvd.nist.gov/vuln/detail/CVE-2022-22585) | iCloud | File or Path Error | File Access | 15.3 |
| [CVE-2021-30906](https://nvd.nist.gov/vuln/detail/CVE-2021-30906) | iCloud | Not Published | Privilege Escalation | 15.1 |

## ppp, Networking, libnetcore, IOUserEthernet and others

Manages network connections and the data that is sent over them.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-39877](https://nvd.nist.gov/vuln/detail/CVE-2026-39877) | IOSkywalkFamily | Memory Error | Kernel Memory Access | 18.7.10, 26.5 |
| [CVE-2026-28906](https://nvd.nist.gov/vuln/detail/CVE-2026-28906) | Networking | Not Published | Data Exposure | 18.7.9, 26.5 |
| [CVE-2026-28896](https://nvd.nist.gov/vuln/detail/CVE-2026-28896) | ppp | Memory Error | Kernel Memory Access | 26.4 |
| [CVE-2025-43202](https://nvd.nist.gov/vuln/detail/CVE-2025-43202) | libnetcore | Memory Error | Memory Corruption | 18.6 |
| [CVE-2025-24194](https://nvd.nist.gov/vuln/detail/CVE-2025-24194) | libnetcore | Logic Error | Memory Disclosure | 18.4 |
| [CVE-2023-41065](https://nvd.nist.gov/vuln/detail/CVE-2023-41065) | bootp | Unprotected Data | Data Exposure | 17 |
| [CVE-2023-40400](https://nvd.nist.gov/vuln/detail/CVE-2023-40400) | libpcap | Not Published | Code Execution | 16.6, 17 |
| [CVE-2023-40396](https://nvd.nist.gov/vuln/detail/CVE-2023-40396) | IOUserEthernet | Memory Error | Kernel Code Execution | 17 |
| [CVE-2022-46716](https://nvd.nist.gov/vuln/detail/CVE-2022-46716) | Networking | Logic Error | Protection Not Applied | 16.2 |
| [CVE-2022-42840](https://nvd.nist.gov/vuln/detail/CVE-2022-42840) | ppp | Memory Error | Kernel Code Execution | 15.7.2, 16.2 |
| [CVE-2022-42839](https://nvd.nist.gov/vuln/detail/CVE-2022-42839) | Networking | Unprotected Data | Data Exposure | 16.2 |
| [CVE-2022-42832](https://nvd.nist.gov/vuln/detail/CVE-2022-42832) | ppp | Race Condition | Kernel Code Execution | 16.1 |
| [CVE-2022-42831](https://nvd.nist.gov/vuln/detail/CVE-2022-42831) | ppp | Race Condition | Kernel Code Execution | 16.1 |
| [CVE-2022-42830](https://nvd.nist.gov/vuln/detail/CVE-2022-42830) | ppp | Memory Error | Kernel Code Execution | 16.1 |
| [CVE-2022-42829](https://nvd.nist.gov/vuln/detail/CVE-2022-42829) | ppp | Use After Free | Kernel Code Execution | 16.1 |
| [CVE-2022-42828](https://nvd.nist.gov/vuln/detail/CVE-2022-42828) | ppp | Memory Error | Kernel Code Execution | 16.1 |
| [CVE-2022-32941](https://nvd.nist.gov/vuln/detail/CVE-2022-32941) | ppp | Out-of-Bounds Access | Code Execution | 15.7.1, 16.1 |

## AppleAVD

Decodes video with a special chip so that it can be played.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2022-22675](https://nvd.nist.gov/vuln/detail/CVE-2022-22675) | Out-of-Bounds Write | Kernel Code Execution | 15.4.1 |
| [CVE-2026-145441](https://nvd.nist.gov/vuln/detail/CVE-2026-145441) | Out-of-Bounds Write | Memory Corruption | 27.3 |
| [CVE-2026-112454](https://nvd.nist.gov/vuln/detail/CVE-2026-112454) | Memory Error | Memory Corruption | 27.2 |
| [CVE-2026-112416](https://nvd.nist.gov/vuln/detail/CVE-2026-112416) | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112415](https://nvd.nist.gov/vuln/detail/CVE-2026-112415) | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-65407](https://nvd.nist.gov/vuln/detail/CVE-2026-65407) | Use After Free | Crash or Denial of Service | 26.6, 27 |
| [CVE-2024-44234](https://nvd.nist.gov/vuln/detail/CVE-2024-44234) | Out-of-Bounds Access | Crash or Denial of Service | 17.7.1, 18.1 |
| [CVE-2024-44233](https://nvd.nist.gov/vuln/detail/CVE-2024-44233) | Out-of-Bounds Access | Crash or Denial of Service | 17.7.1, 18.1 |
| [CVE-2024-44232](https://nvd.nist.gov/vuln/detail/CVE-2024-44232) | Out-of-Bounds Access | Crash or Denial of Service | 17.7.1, 18.1 |
| [CVE-2024-27804](https://nvd.nist.gov/vuln/detail/CVE-2024-27804) | Memory Error | Crash or Denial of Service | 17.5 |
| [CVE-2022-46694](https://nvd.nist.gov/vuln/detail/CVE-2022-46694) | Out-of-Bounds Write | Kernel Code Execution | 15.7.2, 16.2 |
| [CVE-2022-32907](https://nvd.nist.gov/vuln/detail/CVE-2022-32907) | Not Published | Kernel Code Execution | 16 |
| [CVE-2022-32827](https://nvd.nist.gov/vuln/detail/CVE-2022-32827) | Memory Error | Crash or Denial of Service | 16 |
| [CVE-2022-32824](https://nvd.nist.gov/vuln/detail/CVE-2022-32824) | Memory Error | Kernel Memory Access | 15.6 |
| [CVE-2022-32788](https://nvd.nist.gov/vuln/detail/CVE-2022-32788) | Buffer Overflow | Kernel Code Execution | 15.6 |
| [CVE-2022-26702](https://nvd.nist.gov/vuln/detail/CVE-2022-26702) | Use After Free | Kernel Code Execution | 15.5 |
| [CVE-2022-22666](https://nvd.nist.gov/vuln/detail/CVE-2022-22666) | Memory Error | Memory Corruption | 15.4 |

## libarchive, Compression, zlib, BOM

Compresses and unpacks data, for example ZIP files and web pages.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132549](https://nvd.nist.gov/vuln/detail/CVE-2026-132549) | BOM | Permission Error | File Access | 27.3 |
| [CVE-2026-132524](https://nvd.nist.gov/vuln/detail/CVE-2026-132524) | BOM | Memory Error | Memory Corruption | 27.3 |
| [CVE-2026-132470](https://nvd.nist.gov/vuln/detail/CVE-2026-132470) | Compression | Uninitialized Memory | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-113910](https://nvd.nist.gov/vuln/detail/CVE-2026-113910) | Compression | Uninitialized Memory | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-112522](https://nvd.nist.gov/vuln/detail/CVE-2026-112522) | libarchive | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112411](https://nvd.nist.gov/vuln/detail/CVE-2026-112411) | Compression | Uninitialized Memory | Kernel Memory Access | 27.3 |
| [CVE-2026-86870](https://nvd.nist.gov/vuln/detail/CVE-2026-86870) | libarchive | Buffer Overflow | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-28920](https://nvd.nist.gov/vuln/detail/CVE-2026-28920) | zlib | Unprotected Data | Data Exposure | 18.7.9, 26.5 |
| [CVE-2026-4424](https://nvd.nist.gov/vuln/detail/CVE-2026-4424) | libarchive | Not Published | Memory Disclosure | 18.7.10, 26.6 |
| [CVE-2025-5918](https://nvd.nist.gov/vuln/detail/CVE-2025-5918) | libarchive | Not Published | Memory Corruption | 18.7.3, 26.2 |
| [CVE-2024-48958](https://nvd.nist.gov/vuln/detail/CVE-2024-48958) | libarchive | Input Validation Error | Other | 18.4 |
| [CVE-2024-44201](https://nvd.nist.gov/vuln/detail/CVE-2024-44201) | libarchive | Memory Error | Crash or Denial of Service | 17.7.3, 18.1 |
| [CVE-2024-27876](https://nvd.nist.gov/vuln/detail/CVE-2024-27876) | Compression | Race Condition | File Access | 17.7, 18 |
| [CVE-2022-42800](https://nvd.nist.gov/vuln/detail/CVE-2022-42800) | zlib | Not Published | Code Execution | 15.7.1, 16.1 |
| [CVE-2022-37434](https://nvd.nist.gov/vuln/detail/CVE-2022-37434) | zlib | Not Published | Code Execution | 15.7.1, 16.1 |
| [CVE-2021-36976](https://nvd.nist.gov/vuln/detail/CVE-2021-36976) | libarchive | Memory Error | Other | 15.4 |

## Crash Reporter, Logging, MallocStackLogging, Symptom Framework and others

Records crashes, errors and other technical data so that problems can be found.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132508](https://nvd.nist.gov/vuln/detail/CVE-2026-132508) | Logging | Race Condition | Kernel Memory Access | 26.7.4, 27.3 |
| [CVE-2026-84513](https://nvd.nist.gov/vuln/detail/CVE-2026-84513) | Symptom Framework | Unprotected Data | Data Exposure | 26.7, 27 |
| [CVE-2026-28918](https://nvd.nist.gov/vuln/detail/CVE-2026-28918) | CoreSymbolication | Out-of-Bounds Access | Crash or Denial of Service | 26.5 |
| [CVE-2026-28878](https://nvd.nist.gov/vuln/detail/CVE-2026-28878) | Crash Reporter | Unprotected Data | Installed Apps Exposure | 18.7.7, 26.4 |
| [CVE-2025-43365](https://nvd.nist.gov/vuln/detail/CVE-2025-43365) | MetricKit | Denial of Service | Crash or Denial of Service | 18.7.2, 26 |
| [CVE-2025-43294](https://nvd.nist.gov/vuln/detail/CVE-2025-43294) | MallocStackLogging | Input Validation Error | Data Exposure | 26.1 |
| [CVE-2025-31199](https://nvd.nist.gov/vuln/detail/CVE-2025-31199) | Logging | Unprotected Data | Data Exposure | 18.4 |
| [CVE-2024-54513](https://nvd.nist.gov/vuln/detail/CVE-2024-54513) | Crash Reporter | Permission Error | Data Exposure | 18.2 |
| [CVE-2024-27807](https://nvd.nist.gov/vuln/detail/CVE-2024-27807) | Symptom Framework | Not Published | Security Check Bypass | 16.7.8, 17.5 |
| [CVE-2023-40394](https://nvd.nist.gov/vuln/detail/CVE-2023-40394) | Logging | Input Validation Error | Data Exposure | 16.6 |
| [CVE-2023-32428](https://nvd.nist.gov/vuln/detail/CVE-2023-32428) | MallocStackLogging | File or Path Error | Privilege Escalation | 16.5 |
| [CVE-2023-28181](https://nvd.nist.gov/vuln/detail/CVE-2023-28181) | CoreCapture | Memory Error | Kernel Code Execution | 15.7.6, 16.4 |
| [CVE-2023-23520](https://nvd.nist.gov/vuln/detail/CVE-2023-23520) | Crash Reporter | Race Condition | File Access | 16.3 |
| [CVE-2022-32867](https://nvd.nist.gov/vuln/detail/CVE-2022-32867) | Crash Reporter | Unprotected Data | Lock Screen or Physical Access | 16 |
| [CVE-2022-22578](https://nvd.nist.gov/vuln/detail/CVE-2022-22578) | Crash Reporter | Logic Error | Privilege Escalation | 15.3 |
| [CVE-2021-30945](https://nvd.nist.gov/vuln/detail/CVE-2021-30945) | Crash Reporter | Not Published | Privilege Escalation | 15.2 |

## mDNSResponder, libresolv

Finds the addresses of websites and of devices in the same network.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-113931](https://nvd.nist.gov/vuln/detail/CVE-2026-113931) | mDNSResponder | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 |
| [CVE-2026-112607](https://nvd.nist.gov/vuln/detail/CVE-2026-112607) | mDNSResponder | Out-of-Bounds Read | Memory Disclosure | 27.2 |
| [CVE-2026-64724](https://nvd.nist.gov/vuln/detail/CVE-2026-64724) | mDNSResponder | Memory Error | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43668](https://nvd.nist.gov/vuln/detail/CVE-2026-43668) | mDNSResponder | Use After Free | Kernel Memory Access | 18.7.9, 26.5 |
| [CVE-2026-43666](https://nvd.nist.gov/vuln/detail/CVE-2026-43666) | mDNSResponder | Out-of-Bounds Write | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-43653](https://nvd.nist.gov/vuln/detail/CVE-2026-43653) | mDNSResponder | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28985](https://nvd.nist.gov/vuln/detail/CVE-2026-28985) | mDNSResponder | Null Pointer Dereference | Crash or Denial of Service | 26.5 |
| [CVE-2025-31222](https://nvd.nist.gov/vuln/detail/CVE-2025-31222) | mDNSResponder | Logic Error | Privilege Escalation | 18.5 |
| [CVE-2024-44183](https://nvd.nist.gov/vuln/detail/CVE-2024-44183) | mDNSResponder | Logic Error | Crash or Denial of Service | 17.7, 18 |
| [CVE-2023-42846](https://nvd.nist.gov/vuln/detail/CVE-2023-42846) | mDNSResponder | Not Published | Data Exposure | 16.7.2, 17.1 |
| [CVE-2022-32790](https://nvd.nist.gov/vuln/detail/CVE-2022-32790) | libresolv | Not Published | Crash or Denial of Service | 15.5 |
| [CVE-2022-26776](https://nvd.nist.gov/vuln/detail/CVE-2022-26776) | libresolv | Not Published | Code Execution | 15.5 |
| [CVE-2022-26775](https://nvd.nist.gov/vuln/detail/CVE-2022-26775) | libresolv | Integer Overflow | Code Execution | 15.5 |
| [CVE-2022-26708](https://nvd.nist.gov/vuln/detail/CVE-2022-26708) | libresolv | Not Published | Code Execution | 15.5 |

## Authentication Services, Passkeys, Passwords, Password Manager

Saves passwords and passkeys and fills them in when users sign in.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86905](https://nvd.nist.gov/vuln/detail/CVE-2026-86905) | Authentication Services | Not Published | Unauthorized Action | 27 |
| [CVE-2026-65355](https://nvd.nist.gov/vuln/detail/CVE-2026-65355) | Authentication Services | Unprotected Data | Data Exposure | 18.7.10, 26.6.1 |
| [CVE-2025-43360](https://nvd.nist.gov/vuln/detail/CVE-2025-43360) | Authentication Services | User Interface Error | Data Exposure | 26 |
| [CVE-2025-30430](https://nvd.nist.gov/vuln/detail/CVE-2025-30430) | Authentication Services | Not Published | Security Check Bypass | 18.4 |
| [CVE-2025-24180](https://nvd.nist.gov/vuln/detail/CVE-2025-24180) | Authentication Services | Input Validation Error | Cross-Site Access or Script Injection | 18.4 |
| [CVE-2024-54530](https://nvd.nist.gov/vuln/detail/CVE-2024-54530) | Passkeys | Not Published | Security Check Bypass | 18.2 |
| [CVE-2024-54492](https://nvd.nist.gov/vuln/detail/CVE-2024-54492) | Passwords | Encryption Error | Network Interception | 17.7.3, 18.2 |
| [CVE-2024-44276](https://nvd.nist.gov/vuln/detail/CVE-2024-44276) | Passwords | Encryption Error | Network Interception | 18.2 |
| [CVE-2024-44217](https://nvd.nist.gov/vuln/detail/CVE-2024-44217) | Passwords | Permission Error | Security Check Bypass | 18 |
| [CVE-2024-44204](https://nvd.nist.gov/vuln/detail/CVE-2024-44204) | Passwords | Logic Error | Data Exposure | 18.0.1 |
| [CVE-2024-9956](https://nvd.nist.gov/vuln/detail/CVE-2024-9956) | Passkeys | Not Published | Privacy Permission Bypass | 18.3 |
| [CVE-2023-42847](https://nvd.nist.gov/vuln/detail/CVE-2023-42847) | Passkeys | Logic Error | Security Check Bypass | 17.1 |
| [CVE-2023-40401](https://nvd.nist.gov/vuln/detail/CVE-2023-40401) | Passkeys | Permission Error | Security Check Bypass | 16.7, 17 |
| [CVE-2021-30948](https://nvd.nist.gov/vuln/detail/CVE-2021-30948) | Password Manager | User Interface Error | Lock Screen or Physical Access | 15.2 |

## TCC, Privacy, Safety Check

Controls access to photos, contacts, the microphone and other private data.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132413](https://nvd.nist.gov/vuln/detail/CVE-2026-132413) | TCC | Race Condition | Sandbox Escape | 26.7.4, 27.3 |
| [CVE-2026-112609](https://nvd.nist.gov/vuln/detail/CVE-2026-112609) | Safety Check | Not Published | Data Exposure | 27.2 |
| [CVE-2026-86886](https://nvd.nist.gov/vuln/detail/CVE-2026-86886) | TCC | File or Path Error | File Access | 26.7, 27 |
| [CVE-2026-84527](https://nvd.nist.gov/vuln/detail/CVE-2026-84527) | TCC | Unprotected Data | Data Exposure | 27 |
| [CVE-2026-28873](https://nvd.nist.gov/vuln/detail/CVE-2026-28873) | Privacy | Permission Error | Security Check Bypass | 18.7.9, 26.4 |
| [CVE-2024-54558](https://nvd.nist.gov/vuln/detail/CVE-2024-54558) | TCC | User Interface Error | Data Exposure | 18 |
| [CVE-2024-23215](https://nvd.nist.gov/vuln/detail/CVE-2024-23215) | TCC | File or Path Error | Data Exposure | 17.3 |
| [CVE-2023-42947](https://nvd.nist.gov/vuln/detail/CVE-2023-42947) | TCC | File or Path Error | Sandbox Escape | 17.2 |
| [CVE-2023-40424](https://nvd.nist.gov/vuln/detail/CVE-2023-40424) | TCC | Not Published | Data Exposure | 17 |
| [CVE-2023-38614](https://nvd.nist.gov/vuln/detail/CVE-2023-38614) | TCC | Permission Error | Data Exposure | 17 |
| [CVE-2022-46718](https://nvd.nist.gov/vuln/detail/CVE-2022-46718) | TCC | Logic Error | Data Exposure | 15.7.2, 16.2 |
| [CVE-2022-26726](https://nvd.nist.gov/vuln/detail/CVE-2022-26726) | TCC | Not Published | Privacy Permission Bypass | 15.5 |
| [CVE-2021-30964](https://nvd.nist.gov/vuln/detail/CVE-2021-30964) | TCC | Permission Error | Privacy Permission Bypass | 15.2 |
| [CVE-2021-30767](https://nvd.nist.gov/vuln/detail/CVE-2021-30767) | TCC | Logic Error | File Access | 15.2 |

## Time Zone, Preferences, Managed Configuration, System Settings and others

Stores and applies settings of iOS and apps, such as time zone and configuration profiles.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112573](https://nvd.nist.gov/vuln/detail/CVE-2026-112573) | GlobalPreferences | Unprotected Data | Installed Apps Exposure | 26.7.4, 27.2 |
| [CVE-2026-86968](https://nvd.nist.gov/vuln/detail/CVE-2026-86968) | System Preferences | Permission Error | Security Check Bypass | 27.2 |
| [CVE-2026-86887](https://nvd.nist.gov/vuln/detail/CVE-2026-86887) | Time Zone | Unprotected Data | Privacy Permission Bypass | 26.7, 27 |
| [CVE-2026-86883](https://nvd.nist.gov/vuln/detail/CVE-2026-86883) | Managed Configuration | Unprotected Data | Data Exposure | 27 |
| [CVE-2026-64743](https://nvd.nist.gov/vuln/detail/CVE-2026-64743) | Managed Configuration | Permission Error | Data Exposure | 18.7.10, 26.6 |
| [CVE-2025-43530](https://nvd.nist.gov/vuln/detail/CVE-2025-43530) | Settings | Not Published | Data Exposure | 18.7.3 |
| [CVE-2025-43437](https://nvd.nist.gov/vuln/detail/CVE-2025-43437) | Managed Configuration | Unprotected Data | Data Exposure | 26.1 |
| [CVE-2025-24145](https://nvd.nist.gov/vuln/detail/CVE-2025-24145) | Time Zone | Unprotected Data | Data Exposure | 18.3 |
| [CVE-2024-23210](https://nvd.nist.gov/vuln/detail/CVE-2024-23210) | Time Zone | Unprotected Data | Data Exposure | 17.3 |
| [CVE-2023-28202](https://nvd.nist.gov/vuln/detail/CVE-2023-28202) | System Settings | Not Published | Protection Not Applied | 16.5 |
| [CVE-2022-42855](https://nvd.nist.gov/vuln/detail/CVE-2022-42855) | Preferences | Logic Error | Security Check Bypass | 15.7.2, 16.2 |
| [CVE-2022-32859](https://nvd.nist.gov/vuln/detail/CVE-2022-32859) | Time Zone | Logic Error | Data Exposure | 16 |
| [CVE-2022-22609](https://nvd.nist.gov/vuln/detail/CVE-2022-22609) | Preferences | Permission Error | Data Exposure | 15.4 |
| [CVE-2021-30995](https://nvd.nist.gov/vuln/detail/CVE-2021-30995) | Preferences | Race Condition | Privilege Escalation | 15.2 |

## CSS and Page Layout

Decide how a website looks, from fonts and colors to scroll bars.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145377](https://nvd.nist.gov/vuln/detail/CVE-2026-145377) † | Use After Free | Memory Corruption | 27.3 |
| [CVE-2026-112697](https://nvd.nist.gov/vuln/detail/CVE-2026-112697) † | Use After Free | Code Execution | 26.7.2, 27.2 |
| [CVE-2026-112686](https://nvd.nist.gov/vuln/detail/CVE-2026-112686) | Race Condition | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-112651](https://nvd.nist.gov/vuln/detail/CVE-2026-112651) † | Use After Free | Code Execution | 26.7.2, 27.2 |
| [CVE-2026-112640](https://nvd.nist.gov/vuln/detail/CVE-2026-112640) † | Use After Free | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112615](https://nvd.nist.gov/vuln/detail/CVE-2026-112615) | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-43715](https://nvd.nist.gov/vuln/detail/CVE-2026-43715) † | Use After Free | Memory Corruption | 26.5.2 |
| [CVE-2025-31257](https://nvd.nist.gov/vuln/detail/CVE-2025-31257) | Memory Error | Crash or Denial of Service | 18.5 |
| [CVE-2025-24216](https://nvd.nist.gov/vuln/detail/CVE-2025-24216) | Memory Error | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2025-24209](https://nvd.nist.gov/vuln/detail/CVE-2025-24209) | Buffer Overflow | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2024-54502](https://nvd.nist.gov/vuln/detail/CVE-2024-54502) | Not Published | Crash or Denial of Service | 17.7.6, 18.2 |
| [CVE-2024-44192](https://nvd.nist.gov/vuln/detail/CVE-2024-44192) | Not Published | Crash or Denial of Service | 18 |
| [CVE-2024-40782](https://nvd.nist.gov/vuln/detail/CVE-2024-40782) | Use After Free | Crash or Denial of Service | 16.7.9, 17.6 |
| [CVE-2023-42956](https://nvd.nist.gov/vuln/detail/CVE-2023-42956) | Memory Error | Crash or Denial of Service | 17.2 |

## CFNetwork, curl, CFNetwork Proxies, NSURLSession

Loads data from websites and servers for apps.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-20660](https://nvd.nist.gov/vuln/detail/CVE-2026-20660) | CFNetwork | File or Path Error | File Access | 18.7.5, 26.3 |
| [CVE-2026-3784](https://nvd.nist.gov/vuln/detail/CVE-2026-3784) | curl | Not Published | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-3783](https://nvd.nist.gov/vuln/detail/CVE-2026-3783) | curl | Not Published | Data Exposure | 18.7.10, 26.6 |
| [CVE-2025-43223](https://nvd.nist.gov/vuln/detail/CVE-2025-43223) | CFNetwork | Denial of Service | Unauthorized Action | 17.7.9, 18.6 |
| [CVE-2025-43222](https://nvd.nist.gov/vuln/detail/CVE-2025-43222) | CFNetwork | Use After Free | Crash or Denial of Service | 17.7.9 |
| [CVE-2025-14524](https://nvd.nist.gov/vuln/detail/CVE-2025-14524) | curl | Not Published | Data Exposure | 18.7.7, 26.4 |
| [CVE-2025-9086](https://nvd.nist.gov/vuln/detail/CVE-2025-9086) | curl | Not Published | Other | 18.7.3, 26.2 |
| [CVE-2024-9681](https://nvd.nist.gov/vuln/detail/CVE-2024-9681) | curl | Input Validation Error | Other | 17.7.6, 18.4 |
| [CVE-2024-7264](https://nvd.nist.gov/vuln/detail/CVE-2024-7264) | curl | Not Published | Other | 18.7.3, 26.2 |
| [CVE-2023-40392](https://nvd.nist.gov/vuln/detail/CVE-2023-40392) | CFNetwork | Unprotected Data | Data Exposure | 15.7.8, 16.6 |
| [CVE-2023-38596](https://nvd.nist.gov/vuln/detail/CVE-2023-38596) | CFNetwork | Not Published | Protection Not Applied | 17 |
| [CVE-2023-32437](https://nvd.nist.gov/vuln/detail/CVE-2023-32437) | NSURLSession | File or Path Error | Sandbox Escape | 16.6 |
| [CVE-2022-42813](https://nvd.nist.gov/vuln/detail/CVE-2022-42813) | CFNetwork | Signature Check Error | Code Execution | 16.1 |
| [CVE-2021-30966](https://nvd.nist.gov/vuln/detail/CVE-2021-30966) | CFNetwork Proxies | Logic Error | Data Exposure | 15.2 |

## Contacts, Core Recents

Stores names, phone numbers and email addresses of contacts.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132489](https://nvd.nist.gov/vuln/detail/CVE-2026-132489) | Contacts | Permission Error | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-132417](https://nvd.nist.gov/vuln/detail/CVE-2026-132417) | Contacts | Unprotected Data | Data Exposure | 27.3 |
| [CVE-2026-113908](https://nvd.nist.gov/vuln/detail/CVE-2026-113908) | Contacts | Unprotected Data | Data Exposure | 27.2 |
| [CVE-2026-64746](https://nvd.nist.gov/vuln/detail/CVE-2026-64746) | Contacts | Permission Error | Unauthorized Action | 18.7.10, 26.6 |
| [CVE-2026-64734](https://nvd.nist.gov/vuln/detail/CVE-2026-64734) | Contacts | Not Published | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-43797](https://nvd.nist.gov/vuln/detail/CVE-2026-43797) | Contacts | Not Published | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-20686](https://nvd.nist.gov/vuln/detail/CVE-2026-20686) | Contacts | Input Validation Error | Data Exposure | 26.3 |
| [CVE-2025-43426](https://nvd.nist.gov/vuln/detail/CVE-2025-43426) | Contacts | Unprotected Data | Data Exposure | 26.1 |
| [CVE-2024-54550](https://nvd.nist.gov/vuln/detail/CVE-2024-54550) | Contacts | Unprotected Data | Data Exposure | 18.2 |
| [CVE-2023-42857](https://nvd.nist.gov/vuln/detail/CVE-2023-42857) | Contacts | Unprotected Data | Data Exposure | 17.1 |
| [CVE-2023-42823](https://nvd.nist.gov/vuln/detail/CVE-2023-42823) | Core Recents | Unprotected Data | Data Exposure | 16.7.2, 17.1 |
| [CVE-2023-41072](https://nvd.nist.gov/vuln/detail/CVE-2023-41072) | Contacts | Unprotected Data | Data Exposure | 17.1 |
| [CVE-2022-32854](https://nvd.nist.gov/vuln/detail/CVE-2022-32854) | Contacts | Not Published | Privacy Permission Bypass | 15.7, 16 |

## FontParser

Reads the fonts that apps, documents and web pages use.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2023-41990](https://nvd.nist.gov/vuln/detail/CVE-2023-41990) | Cache Error | Code Execution | 15.7.8, 16.3 |
| [CVE-2026-114026](https://nvd.nist.gov/vuln/detail/CVE-2026-114026) | Out-of-Bounds Read | Memory Disclosure | 27.2 |
| [CVE-2026-112683](https://nvd.nist.gov/vuln/detail/CVE-2026-112683) | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112642](https://nvd.nist.gov/vuln/detail/CVE-2026-112642) | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-112432](https://nvd.nist.gov/vuln/detail/CVE-2026-112432) | Unprotected Data | Data Exposure | 27.2 |
| [CVE-2026-86970](https://nvd.nist.gov/vuln/detail/CVE-2026-86970) | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-84597](https://nvd.nist.gov/vuln/detail/CVE-2026-84597) | Out-of-Bounds Read | Memory Disclosure | 27 |
| [CVE-2026-84524](https://nvd.nist.gov/vuln/detail/CVE-2026-84524) | Out-of-Bounds Read | Crash or Denial of Service | 26.7, 27 |
| [CVE-2025-43400](https://nvd.nist.gov/vuln/detail/CVE-2025-43400) | Out-of-Bounds Write | Memory Corruption | 18.7.1, 26.0.1 |
| [CVE-2024-54486](https://nvd.nist.gov/vuln/detail/CVE-2024-54486) | Not Published | Memory Disclosure | 17.7.3, 18.2 |
| [CVE-2023-32366](https://nvd.nist.gov/vuln/detail/CVE-2023-32366) † | Out-of-Bounds Write | Code Execution | 15.7.4, 16.4 |
| [CVE-2023-27956](https://nvd.nist.gov/vuln/detail/CVE-2023-27956) | Memory Error | Memory Disclosure | 15.7.4, 16.4 |
| [CVE-2021-31013](https://nvd.nist.gov/vuln/detail/CVE-2021-31013) | Out-of-Bounds Read | Memory Disclosure | 15.2 |

## Messages

Sends and receives iMessage and text messages.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132548](https://nvd.nist.gov/vuln/detail/CVE-2026-132548) | Permission Error | Data Exposure | 27.3 |
| [CVE-2026-114024](https://nvd.nist.gov/vuln/detail/CVE-2026-114024) | Not Published | Data Exposure | 27.2 |
| [CVE-2026-113961](https://nvd.nist.gov/vuln/detail/CVE-2026-113961) | Permission Error | Data Exposure | 26.7.3, 27.2.1 |
| [CVE-2026-113960](https://nvd.nist.gov/vuln/detail/CVE-2026-113960) | Not Published | Data Exposure | 26.7.3, 27.2.1 |
| [CVE-2026-112682](https://nvd.nist.gov/vuln/detail/CVE-2026-112682) | Input Validation Error | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-86959](https://nvd.nist.gov/vuln/detail/CVE-2026-86959) | Input Validation Error | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-28960](https://nvd.nist.gov/vuln/detail/CVE-2026-28960) | Denial of Service | Crash or Denial of Service | 18.7.10 |
| [CVE-2026-20677](https://nvd.nist.gov/vuln/detail/CVE-2026-20677) | Race Condition | Sandbox Escape | 18.7.5, 26.3 |
| [CVE-2025-46276](https://nvd.nist.gov/vuln/detail/CVE-2025-46276) | Unprotected Data | Data Exposure | 18.7.3, 26.2 |
| [CVE-2024-27800](https://nvd.nist.gov/vuln/detail/CVE-2024-27800) | Not Published | Crash or Denial of Service | 16.7.8, 17.5 |
| [CVE-2024-23287](https://nvd.nist.gov/vuln/detail/CVE-2024-23287) | Unprotected Data | Data Exposure | 17.4 |
| [CVE-2023-28208](https://nvd.nist.gov/vuln/detail/CVE-2023-28208) | Logic Error | Other | 16.3 |
| [CVE-2021-30943](https://nvd.nist.gov/vuln/detail/CVE-2021-30943) | Logic Error | Data Exposure | 15.2 |

## Notes, Journal

Stores notes and journal entries.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2025-43389](https://nvd.nist.gov/vuln/detail/CVE-2025-43389) | Notes | Unprotected Data | Data Exposure | 18.7.2, 26.1 |
| [CVE-2025-43225](https://nvd.nist.gov/vuln/detail/CVE-2025-43225) | Notes | Unprotected Data | Data Exposure | 17.7.9 |
| [CVE-2025-43203](https://nvd.nist.gov/vuln/detail/CVE-2025-43203) | Notes | Cache Error | Lock Screen or Physical Access | 18.7, 26 |
| [CVE-2025-31228](https://nvd.nist.gov/vuln/detail/CVE-2025-31228) | Notes | Authentication Error | Lock Screen or Physical Access | 17.7.7, 18.5 |
| [CVE-2025-31227](https://nvd.nist.gov/vuln/detail/CVE-2025-31227) | Notes | Logic Error | Lock Screen or Physical Access | 18.5 |
| [CVE-2025-30434](https://nvd.nist.gov/vuln/detail/CVE-2025-30434) | Journal | Input Validation Error | Cross-Site Access or Script Injection | 18.4 |
| [CVE-2024-44167](https://nvd.nist.gov/vuln/detail/CVE-2024-44167) | Notes | Not Published | File Access | 18 |
| [CVE-2024-27845](https://nvd.nist.gov/vuln/detail/CVE-2024-27845) | Notes | Unprotected Data | Data Exposure | 17.5 |
| [CVE-2024-27835](https://nvd.nist.gov/vuln/detail/CVE-2024-27835) | Notes | Not Published | Lock Screen or Physical Access | 17.5 |
| [CVE-2024-23283](https://nvd.nist.gov/vuln/detail/CVE-2024-23283) | Notes | Unprotected Data | Data Exposure | 16.7.6 |
| [CVE-2024-23228](https://nvd.nist.gov/vuln/detail/CVE-2024-23228) | Notes | Not Published | Data Exposure | 17.3 |
| [CVE-2022-22673](https://nvd.nist.gov/vuln/detail/CVE-2022-22673) | Notes | Not Published | Crash or Denial of Service | 15.5 |
| [CVE-2021-30932](https://nvd.nist.gov/vuln/detail/CVE-2021-30932) | Notes | Permission Error | Lock Screen or Physical Access | 15.2 |

## IOSurfaceAccelerator, IOSurface

Shares, copies and scales pictures and video frames between apps and the hardware.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2023-28206](https://nvd.nist.gov/vuln/detail/CVE-2023-28206) | IOSurfaceAccelerator | Out-of-Bounds Write | Kernel Code Execution | 15.7.5, 16.4.1 |
| ⚠️ [CVE-2022-26771](https://nvd.nist.gov/vuln/detail/CVE-2022-26771) | IOSurfaceAccelerator | Memory Error | Kernel Code Execution | 15.5 |
| [CVE-2026-145423](https://nvd.nist.gov/vuln/detail/CVE-2026-145423) | IOSurfaceAccelerator | Out-of-Bounds Write | Kernel Memory Access | 27.3 |
| [CVE-2026-132377](https://nvd.nist.gov/vuln/detail/CVE-2026-132377) | IOSurfaceAccelerator | Out-of-Bounds Write | Kernel Memory Access | 27.3 |
| [CVE-2026-112477](https://nvd.nist.gov/vuln/detail/CVE-2026-112477) | IOSurface | Race Condition | Kernel Memory Access | 26.7.2, 27.2 |
| [CVE-2026-64760](https://nvd.nist.gov/vuln/detail/CVE-2026-64760) | IOSurfaceAccelerator | Unprotected Data | Kernel Memory Access | 18.7.10, 27 |
| [CVE-2026-43655](https://nvd.nist.gov/vuln/detail/CVE-2026-43655) | IOSurfaceAccelerator | Out-of-Bounds Read | Kernel Memory Access | 26.5 |
| [CVE-2024-44285](https://nvd.nist.gov/vuln/detail/CVE-2024-44285) | IOSurface | Use After Free | Kernel Memory Access | 18.1 |
| [CVE-2024-44169](https://nvd.nist.gov/vuln/detail/CVE-2024-44169) | IOSurfaceAccelerator | Memory Error | Crash or Denial of Service | 17.7, 18 |
| [CVE-2024-27828](https://nvd.nist.gov/vuln/detail/CVE-2024-27828) | IOSurface | Memory Error | Kernel Code Execution | 17.5 |
| [CVE-2023-32420](https://nvd.nist.gov/vuln/detail/CVE-2023-32420) | IOSurfaceAccelerator | Out-of-Bounds Read | Kernel Memory Access | 16.5 |
| [CVE-2023-32410](https://nvd.nist.gov/vuln/detail/CVE-2023-32410) | IOSurface | Out-of-Bounds Read | Kernel Memory Access | 15.7.6 |
| [CVE-2023-32354](https://nvd.nist.gov/vuln/detail/CVE-2023-32354) | IOSurfaceAccelerator | Out-of-Bounds Read | Kernel Memory Access | 16.5 |

## FileProvider, SMB, Files, DesktopServices

Opens files from the device, cloud services and servers, for example in the Files app.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-145387](https://nvd.nist.gov/vuln/detail/CVE-2026-145387) | SMB | Use After Free | Kernel Memory Access | 27.3 |
| [CVE-2026-132557](https://nvd.nist.gov/vuln/detail/CVE-2026-132557) | SMB | Integer Overflow | Kernel Memory Access | 27.3 |
| [CVE-2026-113896](https://nvd.nist.gov/vuln/detail/CVE-2026-113896) | FileProvider | Race Condition | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112662](https://nvd.nist.gov/vuln/detail/CVE-2026-112662) | DesktopServices | Race Condition | Data Exposure | 27.2 |
| [CVE-2026-112618](https://nvd.nist.gov/vuln/detail/CVE-2026-112618) | Files | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-43659](https://nvd.nist.gov/vuln/detail/CVE-2026-43659) | FileProvider | Race Condition | Data Exposure | 18.7.9, 26.5 |
| [CVE-2025-43498](https://nvd.nist.gov/vuln/detail/CVE-2025-43498) | FileProvider | Permission Error | Data Exposure | 26.1 |
| [CVE-2024-54469](https://nvd.nist.gov/vuln/detail/CVE-2024-54469) | FileProvider | Not Published | Data Exposure | 18 |
| [CVE-2024-44131](https://nvd.nist.gov/vuln/detail/CVE-2024-44131) | FileProvider | File or Path Error | Data Exposure | 18 |
| [CVE-2023-41980](https://nvd.nist.gov/vuln/detail/CVE-2023-41980) | FileProvider | Permission Error | Privacy Permission Bypass | 17 |
| [CVE-2021-31007](https://nvd.nist.gov/vuln/detail/CVE-2021-31007) | FileProvider | Permission Error | Privacy Permission Bypass | 15.1 |
| [CVE-2021-30881](https://nvd.nist.gov/vuln/detail/CVE-2021-30881) | FileProvider | Input Validation Error | Code Execution | 15.1 |

## Spotlight, Siri Suggestions

Searches the device and the internet and suggests apps and content.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112628](https://nvd.nist.gov/vuln/detail/CVE-2026-112628) | Spotlight | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112567](https://nvd.nist.gov/vuln/detail/CVE-2026-112567) | Spotlight | Not Published | Privacy Permission Bypass | 27.2 |
| [CVE-2026-86890](https://nvd.nist.gov/vuln/detail/CVE-2026-86890) | Siri Suggestions | Logic Error | Lock Screen or Physical Access | 26.7, 27 |
| [CVE-2026-84621](https://nvd.nist.gov/vuln/detail/CVE-2026-84621) | Spotlight | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-28974](https://nvd.nist.gov/vuln/detail/CVE-2026-28974) | Spotlight | Permission Error | Crash or Denial of Service | 26.5 |
| [CVE-2026-20680](https://nvd.nist.gov/vuln/detail/CVE-2026-20680) | Spotlight | Permission Error | Data Exposure | 18.7.5, 26.3 |
| [CVE-2025-43418](https://nvd.nist.gov/vuln/detail/CVE-2025-43418) † | Spotlight | Lock Screen Error | Lock Screen or Physical Access | 18.7.2, 26.1 |
| [CVE-2024-44251](https://nvd.nist.gov/vuln/detail/CVE-2024-44251) † | Spotlight | Not Published | Lock Screen or Physical Access | 18.1 |
| [CVE-2024-44235](https://nvd.nist.gov/vuln/detail/CVE-2024-44235) † | Spotlight | Not Published | Lock Screen or Physical Access | 18.1 |
| [CVE-2024-27806](https://nvd.nist.gov/vuln/detail/CVE-2024-27806) | Spotlight | Input Validation Error | Data Exposure | 16.7.8, 17.5 |
| [CVE-2024-23241](https://nvd.nist.gov/vuln/detail/CVE-2024-23241) | Spotlight | Not Published | Data Exposure | 17.4 |
| [CVE-2022-26704](https://nvd.nist.gov/vuln/detail/CVE-2022-26704) | Spotlight | File or Path Error | Privilege Escalation | 15.5, 27.2 |

## Software Update, Assets, BackgroundAssets, PackageKit and others

Downloads and installs updates, other software and extra content for apps.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132430](https://nvd.nist.gov/vuln/detail/CVE-2026-132430) | Software Update | Permission Error | File Access | 26.7.4, 27.3 |
| [CVE-2026-84609](https://nvd.nist.gov/vuln/detail/CVE-2026-84609) | Software Update | Permission Error | File Access | 27 |
| [CVE-2026-65406](https://nvd.nist.gov/vuln/detail/CVE-2026-65406) | BackgroundAssets | Logic Error | Data Exposure | 26.7, 27 |
| [CVE-2026-64707](https://nvd.nist.gov/vuln/detail/CVE-2026-64707) | BackgroundAssets | Permission Error | File Access | 18.7.10, 26.6 |
| [CVE-2025-43444](https://nvd.nist.gov/vuln/detail/CVE-2025-43444) | Installer | Permission Error | Data Exposure | 18.7.2, 26.1 |
| [CVE-2025-43407](https://nvd.nist.gov/vuln/detail/CVE-2025-43407) | Assets | Permission Error | Sandbox Escape | 18.7.2, 26.1 |
| [CVE-2025-31262](https://nvd.nist.gov/vuln/detail/CVE-2025-31262) | PackageKit | Permission Error | File Access | 18.3 |
| [CVE-2023-42896](https://nvd.nist.gov/vuln/detail/CVE-2023-42896) | Assets | File or Path Error | File Access | 16.7.3, 17.2 |
| [CVE-2022-42849](https://nvd.nist.gov/vuln/detail/CVE-2022-42849) | Software Update | Permission Error | Privilege Escalation | 16.2 |
| [CVE-2022-42791](https://nvd.nist.gov/vuln/detail/CVE-2022-42791) | Software Update | Race Condition | Kernel Code Execution | 16 |
| [CVE-2022-32857](https://nvd.nist.gov/vuln/detail/CVE-2022-32857) | Software Update | Encryption Error | Network Interception | 15.6 |
| [CVE-2022-22639](https://nvd.nist.gov/vuln/detail/CVE-2022-22639) | Software Update | Logic Error | Privilege Escalation | 15.4 |

## Address Bar

Shows which website you are visiting.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2025-43493](https://nvd.nist.gov/vuln/detail/CVE-2025-43493) | Not Published | Spoofing | 18.7.2, 26.1 |
| [CVE-2025-30467](https://nvd.nist.gov/vuln/detail/CVE-2025-30467) | Not Published | Spoofing | 18.4 |
| [CVE-2025-24128](https://nvd.nist.gov/vuln/detail/CVE-2025-24128) | Not Published | Spoofing | 18.3 |
| [CVE-2023-42843](https://nvd.nist.gov/vuln/detail/CVE-2023-42843) | User Interface Error | Spoofing | 16.7.2, 17.1 |
| [CVE-2022-46725](https://nvd.nist.gov/vuln/detail/CVE-2022-46725) | User Interface Error | Spoofing | 16.4 |
| [CVE-2022-46705](https://nvd.nist.gov/vuln/detail/CVE-2022-46705) | User Interface Error | Spoofing | 15.7.2, 16.2 |
| [CVE-2022-46695](https://nvd.nist.gov/vuln/detail/CVE-2022-46695) | User Interface Error | Spoofing | 15.7.2, 16.2 |
| [CVE-2022-42799](https://nvd.nist.gov/vuln/detail/CVE-2022-42799) | User Interface Error | Spoofing | 16.1 |
| [CVE-2022-32919](https://nvd.nist.gov/vuln/detail/CVE-2022-32919) | User Interface Error | Spoofing | 16.2 |
| [CVE-2022-32891](https://nvd.nist.gov/vuln/detail/CVE-2022-32891) | User Interface Error | Spoofing | 16 |
| [CVE-2022-32816](https://nvd.nist.gov/vuln/detail/CVE-2022-32816) | User Interface Error | Spoofing | 15.6 |
| [CVE-2022-32795](https://nvd.nist.gov/vuln/detail/CVE-2022-32795) | Not Published | Spoofing | 15.7, 16 |

## Video and Audio Playback

Plays films, clips and music on websites.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-113955](https://nvd.nist.gov/vuln/detail/CVE-2026-113955) | Website Isolation Error | Data Exposure | 26.7.2 |
| [CVE-2026-113952](https://nvd.nist.gov/vuln/detail/CVE-2026-113952) | Logic Error | Protection Not Applied | 26.7.2, 27.2 |
| [CVE-2026-112669](https://nvd.nist.gov/vuln/detail/CVE-2026-112669) | Race Condition | Crash or Denial of Service | 27.2 |
| [CVE-2026-64782](https://nvd.nist.gov/vuln/detail/CVE-2026-64782) | Memory Error | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-43734](https://nvd.nist.gov/vuln/detail/CVE-2026-43734) | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2025-43480](https://nvd.nist.gov/vuln/detail/CVE-2025-43480) | Not Published | Cross-Site Access or Script Injection | 26.1 |
| [CVE-2025-43435](https://nvd.nist.gov/vuln/detail/CVE-2025-43435) | Memory Error | Crash or Denial of Service | 18.7.2, 26.1 |
| [CVE-2025-30425](https://nvd.nist.gov/vuln/detail/CVE-2025-30425) | Not Published | Data Exposure | 17.7.6, 18.4 |
| [CVE-2024-54551](https://nvd.nist.gov/vuln/detail/CVE-2024-54551) | Memory Error | Crash or Denial of Service | 17.6 |
| [CVE-2024-23213](https://nvd.nist.gov/vuln/detail/CVE-2024-23213) † | Memory Error | Code Execution | 16.7.5, 17.3 |
| [CVE-2023-32423](https://nvd.nist.gov/vuln/detail/CVE-2023-32423) | Buffer Overflow | Data Exposure | 16.5 |
| [CVE-2023-32402](https://nvd.nist.gov/vuln/detail/CVE-2023-32402) | Out-of-Bounds Read | Data Exposure | 16.5 |

## Private Browsing

Opens websites without saving the history and can lock its tabs.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2024-54542](https://nvd.nist.gov/vuln/detail/CVE-2024-54542) | Authentication Error | Lock Screen or Physical Access | 18.2 |
| [CVE-2024-44229](https://nvd.nist.gov/vuln/detail/CVE-2024-44229) | Unprotected Data | Data Exposure | 18.1 |
| [CVE-2024-44202](https://nvd.nist.gov/vuln/detail/CVE-2024-44202) | Authentication Error | Lock Screen or Physical Access | 18 |
| [CVE-2024-44127](https://nvd.nist.gov/vuln/detail/CVE-2024-44127) | Not Published | Lock Screen or Physical Access | 17.7, 18 |
| [CVE-2024-40794](https://nvd.nist.gov/vuln/detail/CVE-2024-40794) | Not Published | Lock Screen or Physical Access | 17.6 |
| [CVE-2024-23273](https://nvd.nist.gov/vuln/detail/CVE-2024-23273) | Not Published | Lock Screen or Physical Access | 17.4 |
| [CVE-2024-23256](https://nvd.nist.gov/vuln/detail/CVE-2024-23256) | Logic Error | Data Exposure | 17.4 |
| [CVE-2024-23211](https://nvd.nist.gov/vuln/detail/CVE-2024-23211) | Unprotected Data | Data Exposure | 16.7.5, 17.3 |
| [CVE-2023-42973](https://nvd.nist.gov/vuln/detail/CVE-2023-42973) | User Interface Error | Lock Screen or Physical Access | 17 |
| [CVE-2023-42939](https://nvd.nist.gov/vuln/detail/CVE-2023-42939) | Logic Error | Data Exposure | 17.1 |
| [CVE-2023-42923](https://nvd.nist.gov/vuln/detail/CVE-2023-42923) | Not Published | Lock Screen or Physical Access | 17.2 |
| [CVE-2022-26731](https://nvd.nist.gov/vuln/detail/CVE-2022-26731) | Logic Error | Data Exposure | 15.5 |

## Safari

The web browser of iOS.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-84518](https://nvd.nist.gov/vuln/detail/CVE-2026-84518) | Not Published | Installed Apps Exposure | 27 |
| [CVE-2025-43503](https://nvd.nist.gov/vuln/detail/CVE-2025-43503) | User Interface Error | Spoofing | 18.7.2, 26.1 |
| [CVE-2025-43502](https://nvd.nist.gov/vuln/detail/CVE-2025-43502) | Unprotected Data | Privacy Permission Bypass | 26.1 |
| [CVE-2025-31185](https://nvd.nist.gov/vuln/detail/CVE-2025-31185) | Logic Error | Lock Screen or Physical Access | 18.3 |
| [CVE-2025-24113](https://nvd.nist.gov/vuln/detail/CVE-2025-24113) | User Interface Error | Spoofing | 17.7.6, 18.4 |
| [CVE-2024-23259](https://nvd.nist.gov/vuln/detail/CVE-2024-23259) | Not Published | Crash or Denial of Service | 16.7.6, 17.4 |
| [CVE-2024-23220](https://nvd.nist.gov/vuln/detail/CVE-2024-23220) | Cache Error | Data Exposure | 17.4 |
| [CVE-2023-40417](https://nvd.nist.gov/vuln/detail/CVE-2023-40417) | User Interface Error | Spoofing | 17 |
| [CVE-2023-35990](https://nvd.nist.gov/vuln/detail/CVE-2023-35990) | Not Published | Installed Apps Exposure | 16.7, 17 |
| [CVE-2023-28194](https://nvd.nist.gov/vuln/detail/CVE-2023-28194) | Not Published | Unauthorized Action | 16.4 |
| [CVE-2023-23512](https://nvd.nist.gov/vuln/detail/CVE-2023-23512) | Cache Error | Crash or Denial of Service | 16.3 |
| [CVE-2022-42817](https://nvd.nist.gov/vuln/detail/CVE-2022-42817) | Logic Error | Data Exposure | 15.7.1, 16.1 |

## libxml2, libexpat

Reads XML, a common format for structured data in apps and web pages.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2025-59375](https://nvd.nist.gov/vuln/detail/CVE-2025-59375) | libexpat | Not Published | Crash or Denial of Service | 18.7.5, 26.3 |
| [CVE-2025-27113](https://nvd.nist.gov/vuln/detail/CVE-2025-27113) | libxml2 | Not Published | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2024-56171](https://nvd.nist.gov/vuln/detail/CVE-2024-56171) | libxml2 | Not Published | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2024-45490](https://nvd.nist.gov/vuln/detail/CVE-2024-45490) | libexpat | Not Published | Code Execution | 17.7.3, 18.2 |
| [CVE-2024-44198](https://nvd.nist.gov/vuln/detail/CVE-2024-44198) | libxml2 | Integer Overflow | Crash or Denial of Service | 18 |
| [CVE-2024-8176](https://nvd.nist.gov/vuln/detail/CVE-2024-8176) | libexpat | Not Published | Code Execution | 17.7.7, 18.5 |
| [CVE-2023-42869](https://nvd.nist.gov/vuln/detail/CVE-2023-42869) | libxml2 | Memory Error | Other | 16.5 |
| [CVE-2023-29469](https://nvd.nist.gov/vuln/detail/CVE-2023-29469) | libxml2 | Memory Error | Other | 16.5 |
| [CVE-2022-40304](https://nvd.nist.gov/vuln/detail/CVE-2022-40304) | libxml2 | Not Published | Code Execution | 15.7.2, 16.1.1 |
| [CVE-2022-40303](https://nvd.nist.gov/vuln/detail/CVE-2022-40303) | libxml2 | Integer Overflow | Code Execution | 15.7.2, 16.1.1 |
| [CVE-2022-32823](https://nvd.nist.gov/vuln/detail/CVE-2022-32823) | libxml2 | Uninitialized Memory | Data Exposure | 15.6 |
| [CVE-2022-23308](https://nvd.nist.gov/vuln/detail/CVE-2022-23308) | libxml2 | Use After Free | Code Execution | 15.5 |

## Sync Services, MobileBackup, Backup, Setup Assistant and others

Handles setup, backup, reset and data transfer, also with a computer.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86976](https://nvd.nist.gov/vuln/detail/CVE-2026-86976) | Sync Services | Permission Error | Data Exposure | 27 |
| [CVE-2026-84598](https://nvd.nist.gov/vuln/detail/CVE-2026-84598) | MobileBackup | File or Path Error | Lock Screen or Physical Access | 26.7, 27 |
| [CVE-2026-65411](https://nvd.nist.gov/vuln/detail/CVE-2026-65411) | MobileBackup | File or Path Error | File Access | 26.7, 27 |
| [CVE-2026-28876](https://nvd.nist.gov/vuln/detail/CVE-2026-28876) | DeviceLink | File or Path Error | Data Exposure | 18.7.7, 26.4 |
| [CVE-2026-20694](https://nvd.nist.gov/vuln/detail/CVE-2026-20694) | MigrationKit | File or Path Error | Data Exposure | 26.3 |
| [CVE-2025-24193](https://nvd.nist.gov/vuln/detail/CVE-2025-24193) | MobileLockdown | Authentication Error | Lock Screen or Physical Access | 18.4 |
| [CVE-2024-44164](https://nvd.nist.gov/vuln/detail/CVE-2024-44164) | Sync Services | Not Published | Privacy Permission Bypass | 17.7 |
| [CVE-2024-27847](https://nvd.nist.gov/vuln/detail/CVE-2024-27847) | Sync Services | Not Published | Privacy Permission Bypass | 16.7.8, 17.5 |
| [CVE-2024-23219](https://nvd.nist.gov/vuln/detail/CVE-2024-23219) | Reset Services | Authentication Error | Protection Not Applied | 17.3 |
| [CVE-2023-42855](https://nvd.nist.gov/vuln/detail/CVE-2023-42855) | Setup Assistant | Not Published | Lock Screen or Physical Access | 17.1 |
| [CVE-2022-32929](https://nvd.nist.gov/vuln/detail/CVE-2022-32929) | Backup | Permission Error | Data Exposure | 15.7.1, 16.1 |

## Game Center

Connects players in games and shows friends, scores and achievements.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132445](https://nvd.nist.gov/vuln/detail/CVE-2026-132445) | Signature Check Error | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-132441](https://nvd.nist.gov/vuln/detail/CVE-2026-132441) | Permission Error | Data Exposure | 27.3 |
| [CVE-2026-64740](https://nvd.nist.gov/vuln/detail/CVE-2026-64740) | File or Path Error | Sandbox Escape | 18.7.10, 26.6 |
| [CVE-2026-43796](https://nvd.nist.gov/vuln/detail/CVE-2026-43796) | Unprotected Data | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-20649](https://nvd.nist.gov/vuln/detail/CVE-2026-20649) | Unprotected Data | Data Exposure | 26.3 |
| [CVE-2024-40850](https://nvd.nist.gov/vuln/detail/CVE-2024-40850) | File or Path Error | Data Exposure | 17.7, 18 |
| [CVE-2023-42953](https://nvd.nist.gov/vuln/detail/CVE-2023-42953) | Permission Error | Data Exposure | 17.1 |
| [CVE-2023-40395](https://nvd.nist.gov/vuln/detail/CVE-2023-40395) | Cache Error | Data Exposure | 16.7, 17 |
| [CVE-2021-31000](https://nvd.nist.gov/vuln/detail/CVE-2021-31000) | Permission Error | Data Exposure | 15.2 |
| [CVE-2021-30896](https://nvd.nist.gov/vuln/detail/CVE-2021-30896) | Logic Error | Data Exposure | 15.0.2 |
| [CVE-2021-30895](https://nvd.nist.gov/vuln/detail/CVE-2021-30895) | Logic Error | Data Exposure | 15.0.2 |

## Maps, GeoServices

Shows maps, places and routes.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112707](https://nvd.nist.gov/vuln/detail/CVE-2026-112707) | Maps | Unprotected Data | Installed Apps Exposure | 26.7.2, 27.2 |
| [CVE-2026-64738](https://nvd.nist.gov/vuln/detail/CVE-2026-64738) | Maps | Permission Error | Sandbox Escape | 18.7.10 |
| [CVE-2026-28870](https://nvd.nist.gov/vuln/detail/CVE-2026-28870) | GeoServices | Unprotected Data | Data Exposure | 18.7.9, 26.4 |
| [CVE-2025-30470](https://nvd.nist.gov/vuln/detail/CVE-2025-30470) | Maps | File or Path Error | Data Exposure | 18.4 |
| [CVE-2024-27810](https://nvd.nist.gov/vuln/detail/CVE-2024-27810) | Maps | File or Path Error | Data Exposure | 17.5 |
| [CVE-2023-42957](https://nvd.nist.gov/vuln/detail/CVE-2023-42957) | Maps | Permission Error | Data Exposure | 17 |
| [CVE-2023-40427](https://nvd.nist.gov/vuln/detail/CVE-2023-40427) | Maps | Cache Error | Data Exposure | 17 |
| [CVE-2023-32392](https://nvd.nist.gov/vuln/detail/CVE-2023-32392) | GeoServices | Unprotected Data | Data Exposure | 16.5 |
| [CVE-2023-23503](https://nvd.nist.gov/vuln/detail/CVE-2023-23503) | Maps | Logic Error | Privacy Permission Bypass | 15.7.3, 16.3 |
| [CVE-2022-48610](https://nvd.nist.gov/vuln/detail/CVE-2022-48610) | Maps | Not Published | Data Exposure | 16.2 |
| [CVE-2022-32883](https://nvd.nist.gov/vuln/detail/CVE-2022-32883) | Maps | Logic Error | Data Exposure | 15.7, 16 |

## CoreText, TextKit, UIFoundation

Arranges and draws text in apps.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112656](https://nvd.nist.gov/vuln/detail/CVE-2026-112656) | CoreText | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 |
| [CVE-2026-84605](https://nvd.nist.gov/vuln/detail/CVE-2026-84605) | TextKit | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-84596](https://nvd.nist.gov/vuln/detail/CVE-2026-84596) | CoreText | Out-of-Bounds Read | Memory Disclosure | 27 |
| [CVE-2026-65412](https://nvd.nist.gov/vuln/detail/CVE-2026-65412) | CoreText | Null Pointer Dereference | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-28852](https://nvd.nist.gov/vuln/detail/CVE-2026-28852) | UIFoundation | Buffer Overflow | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2025-43445](https://nvd.nist.gov/vuln/detail/CVE-2025-43445) | CoreText | Out-of-Bounds Read | Memory Corruption | 18.7.2, 26.1 |
| [CVE-2025-24182](https://nvd.nist.gov/vuln/detail/CVE-2025-24182) | CoreText | Out-of-Bounds Read | Memory Disclosure | 18.4 |
| [CVE-2024-44302](https://nvd.nist.gov/vuln/detail/CVE-2024-44302) | CoreText | Not Published | Memory Disclosure | 17.7.1, 18.1 |
| [CVE-2024-44240](https://nvd.nist.gov/vuln/detail/CVE-2024-44240) | CoreText | Not Published | Memory Disclosure | 17.7.1, 18.1 |
| [CVE-2023-28188](https://nvd.nist.gov/vuln/detail/CVE-2023-28188) | TextKit | Denial of Service | Crash or Denial of Service | 16.4 |
| [CVE-2022-32839](https://nvd.nist.gov/vuln/detail/CVE-2022-32839) | CoreText | Out-of-Bounds Access | Code Execution | 15.6 |

## NetworkExtension

Handles VPN connections and filters for network traffic.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-84626](https://nvd.nist.gov/vuln/detail/CVE-2026-84626) | Unprotected Data | Installed Apps Exposure | 26.7, 27 |
| [CVE-2026-43695](https://nvd.nist.gov/vuln/detail/CVE-2026-43695) | Permission Error | Data Exposure | 27 |
| [CVE-2025-30426](https://nvd.nist.gov/vuln/detail/CVE-2025-30426) | Permission Error | Installed Apps Exposure | 17.7.6, 18.4 |
| [CVE-2024-44147](https://nvd.nist.gov/vuln/detail/CVE-2024-44147) | Not Published | Privacy Permission Bypass | 18 |
| [CVE-2024-40796](https://nvd.nist.gov/vuln/detail/CVE-2024-40796) | Unprotected Data | Data Exposure | 16.7.9 |
| [CVE-2023-32403](https://nvd.nist.gov/vuln/detail/CVE-2023-32403) | Unprotected Data | Data Exposure | 15.7.6, 16.5 |
| [CVE-2023-28182](https://nvd.nist.gov/vuln/detail/CVE-2023-28182) | Authentication Error | Spoofing | 15.7.4, 16.4 |
| [CVE-2022-46715](https://nvd.nist.gov/vuln/detail/CVE-2022-46715) | Logic Error | Privacy Permission Bypass | 16.1 |
| [CVE-2022-22659](https://nvd.nist.gov/vuln/detail/CVE-2022-22659) | Logic Error | Network Interception | 15.4 |
| [CVE-2021-30988](https://nvd.nist.gov/vuln/detail/CVE-2021-30988) | Permission Error | Installed Apps Exposure | 15.2 |
| [CVE-2021-30967](https://nvd.nist.gov/vuln/detail/CVE-2021-30967) | Permission Error | Data Exposure | 15.2 |

## Find My

Finds lost devices and shows the location of family and friends.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2025-43507](https://nvd.nist.gov/vuln/detail/CVE-2025-43507) | Unprotected Data | Data Exposure | 18.7.2, 26.1 |
| [CVE-2025-31279](https://nvd.nist.gov/vuln/detail/CVE-2025-31279) | Permission Error | Data Exposure | 17.7.9 |
| [CVE-2024-27839](https://nvd.nist.gov/vuln/detail/CVE-2024-27839) | Unprotected Data | Data Exposure | 17.5 |
| [CVE-2023-42922](https://nvd.nist.gov/vuln/detail/CVE-2023-42922) | Unprotected Data | Data Exposure | 16.7.3, 17.2 |
| [CVE-2023-42834](https://nvd.nist.gov/vuln/detail/CVE-2023-42834) | Unprotected Data | Data Exposure | 17.1 |
| [CVE-2023-40437](https://nvd.nist.gov/vuln/detail/CVE-2023-40437) | Unprotected Data | Data Exposure | 16.6 |
| [CVE-2023-40413](https://nvd.nist.gov/vuln/detail/CVE-2023-40413) | Cache Error | Data Exposure | 16.7.2, 17.1 |
| [CVE-2023-32416](https://nvd.nist.gov/vuln/detail/CVE-2023-32416) | Logic Error | Data Exposure | 15.7.8, 16.6 |
| [CVE-2023-28195](https://nvd.nist.gov/vuln/detail/CVE-2023-28195) | Unprotected Data | Data Exposure | 16.4 |
| [CVE-2023-23537](https://nvd.nist.gov/vuln/detail/CVE-2023-23537) | Unprotected Data | Data Exposure | 15.7.4, 16.4 |

## CoreUtils, AirDrop, rapportd, Handoff

Connects nearby devices, for example to share files or continue work on another device.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132447](https://nvd.nist.gov/vuln/detail/CVE-2026-132447) | rapportd | Integer Overflow | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-113969](https://nvd.nist.gov/vuln/detail/CVE-2026-113969) | rapportd | Logic Error | Security Check Bypass | 18.7.12, 26.7.3, 27.2.1 |
| [CVE-2026-113965](https://nvd.nist.gov/vuln/detail/CVE-2026-113965) | CoreUtils | Not Published | Security Check Bypass | 18.7.12, 26.7.3, 27.2.1 |
| [CVE-2026-113964](https://nvd.nist.gov/vuln/detail/CVE-2026-113964) | CoreUtils | Logic Error | Security Check Bypass | 18.7.12, 26.7.3, 27.2.1 |
| [CVE-2026-43667](https://nvd.nist.gov/vuln/detail/CVE-2026-43667) | AirDrop | Denial of Service | Crash or Denial of Service | 18.7.10, 26.5 |
| [CVE-2026-28886](https://nvd.nist.gov/vuln/detail/CVE-2026-28886) | CoreUtils | Null Pointer Dereference | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2025-31203](https://nvd.nist.gov/vuln/detail/CVE-2025-31203) | CoreUtils | Integer Overflow | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2025-30463](https://nvd.nist.gov/vuln/detail/CVE-2025-30463) | Handoff | Permission Error | Data Exposure | 18.4 |
| [CVE-2025-24097](https://nvd.nist.gov/vuln/detail/CVE-2025-24097) | AirDrop | Permission Error | File Access | 17.7.7, 18.4 |
| [CVE-2024-54564](https://nvd.nist.gov/vuln/detail/CVE-2024-54564) | AirDrop | Not Published | Protection Not Applied | 17.6 |

## MediaRemote, Apple TV Remote

Controls the playback of music and video, for example from the Lock Screen.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-113971](https://nvd.nist.gov/vuln/detail/CVE-2026-113971) | MediaRemote | Lock Screen Error | Lock Screen or Physical Access | 18.7.12, 26.5 |
| [CVE-2026-112687](https://nvd.nist.gov/vuln/detail/CVE-2026-112687) | MediaRemote | Not Published | Memory Corruption | 27.2 |
| [CVE-2026-86880](https://nvd.nist.gov/vuln/detail/CVE-2026-86880) | MediaRemote | Permission Error | Data Exposure | 26.7.2, 27 |
| [CVE-2026-84628](https://nvd.nist.gov/vuln/detail/CVE-2026-84628) | MediaRemote | Permission Error | Data Exposure | 27 |
| [CVE-2026-43723](https://nvd.nist.gov/vuln/detail/CVE-2026-43723) | MediaRemote | File or Path Error | Privilege Escalation | 18.7.10, 26.6 |
| [CVE-2025-46308](https://nvd.nist.gov/vuln/detail/CVE-2025-46308) | MediaRemote | Permission Error | Data Exposure | 18.4 |
| [CVE-2025-43449](https://nvd.nist.gov/vuln/detail/CVE-2025-43449) | Apple TV Remote | Cache Error | Data Exposure | 26.1 |
| [CVE-2024-23297](https://nvd.nist.gov/vuln/detail/CVE-2024-23297) | MediaRemote | Not Published | Data Exposure | 17.4 |
| [CVE-2023-28826](https://nvd.nist.gov/vuln/detail/CVE-2023-28826) | MediaRemote | Unprotected Data | Data Exposure | 16.7.6 |
| [CVE-2022-22670](https://nvd.nist.gov/vuln/detail/CVE-2022-22670) | MediaRemote | Permission Error | Installed Apps Exposure | 15.4 |

## Weather

Shows the weather for the current location and other places.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2025-31220](https://nvd.nist.gov/vuln/detail/CVE-2025-31220) | Unprotected Data | Data Exposure | 17.7.7 |
| [CVE-2024-44290](https://nvd.nist.gov/vuln/detail/CVE-2024-44290) | Unprotected Data | Data Exposure | 18.1 |
| [CVE-2023-41254](https://nvd.nist.gov/vuln/detail/CVE-2023-41254) | Unprotected Data | Data Exposure | 16.7.2, 17.1 |
| [CVE-2023-38605](https://nvd.nist.gov/vuln/detail/CVE-2023-38605) | Unprotected Data | Data Exposure | 15.7.8, 16.6 |
| [CVE-2023-32415](https://nvd.nist.gov/vuln/detail/CVE-2023-32415) | Unprotected Data | Data Exposure | 16.5 |
| [CVE-2023-23511](https://nvd.nist.gov/vuln/detail/CVE-2023-23511) | Memory Error | Privacy Permission Bypass | 16.3 |
| [CVE-2022-46703](https://nvd.nist.gov/vuln/detail/CVE-2022-46703) | Logic Error | Data Exposure | 15.7.2, 16.2 |
| [CVE-2022-42866](https://nvd.nist.gov/vuln/detail/CVE-2022-42866) | Cache Error | Data Exposure | 16.2 |
| [CVE-2022-42792](https://nvd.nist.gov/vuln/detail/CVE-2022-42792) | Unprotected Data | Data Exposure | 16.1 |
| [CVE-2022-32875](https://nvd.nist.gov/vuln/detail/CVE-2022-32875) | Logic Error | Data Exposure | 16 |

## History and Navigation

Open links, remember visited pages and go back and forward.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-64778](https://nvd.nist.gov/vuln/detail/CVE-2026-64778) | Not Published | Data Exposure | 18.7.10, 26.6.1 |
| [CVE-2026-43804](https://nvd.nist.gov/vuln/detail/CVE-2026-43804) | Not Published | Crash or Denial of Service | 26.6 |
| [CVE-2026-20656](https://nvd.nist.gov/vuln/detail/CVE-2026-20656) | Logic Error | Data Exposure | 18.7.5 |
| [CVE-2026-20643](https://nvd.nist.gov/vuln/detail/CVE-2026-20643) | Website Isolation Error | Cross-Site Access or Script Injection | 18.7.7, 26.4 |
| [CVE-2025-31254](https://nvd.nist.gov/vuln/detail/CVE-2025-31254) | Input Validation Error | Unauthorized Action | 26 |
| [CVE-2025-24208](https://nvd.nist.gov/vuln/detail/CVE-2025-24208) | Website Isolation Error | Cross-Site Access or Script Injection | 18.4 |
| [CVE-2024-27838](https://nvd.nist.gov/vuln/detail/CVE-2024-27838) | Not Published | Data Exposure | 16.7.8, 17.5 |
| [CVE-2023-42951](https://nvd.nist.gov/vuln/detail/CVE-2023-42951) | Cache Error | Protection Not Applied | 17.1 |
| [CVE-2023-41977](https://nvd.nist.gov/vuln/detail/CVE-2023-41977) | Cache Error | Data Exposure | 16.7.2 |
| [CVE-2023-38599](https://nvd.nist.gov/vuln/detail/CVE-2023-38599) | Logic Error | Data Exposure | 15.7.8, 16.6 |

## Content Security Policy

Lets websites decide which scripts and files may load.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-43660](https://nvd.nist.gov/vuln/detail/CVE-2026-43660) | Input Validation Error | Cross-Site Access or Script Injection | 18.7.9, 26.5 |
| [CVE-2026-28907](https://nvd.nist.gov/vuln/detail/CVE-2026-28907) | Input Validation Error | Cross-Site Access or Script Injection | 18.7.9, 26.5 |
| [CVE-2026-20665](https://nvd.nist.gov/vuln/detail/CVE-2026-20665) | Not Published | Cross-Site Access or Script Injection | 18.7.7, 26.4 |
| [CVE-2024-23284](https://nvd.nist.gov/vuln/detail/CVE-2024-23284) | Logic Error | Cross-Site Access or Script Injection | 16.7.6, 17.4 |
| [CVE-2024-23263](https://nvd.nist.gov/vuln/detail/CVE-2024-23263) | Logic Error | Cross-Site Access or Script Injection | 16.7.6, 17.4 |
| [CVE-2023-32370](https://nvd.nist.gov/vuln/detail/CVE-2023-32370) | Logic Error | Cross-Site Access or Script Injection | 16.4 |
| [CVE-2022-22592](https://nvd.nist.gov/vuln/detail/CVE-2022-22592) | Logic Error | Cross-Site Access or Script Injection | 15.3 |
| [CVE-2021-30888](https://nvd.nist.gov/vuln/detail/CVE-2021-30888) | Unprotected Data | Cross-Site Access or Script Injection | 15.1 |
| [CVE-2021-30887](https://nvd.nist.gov/vuln/detail/CVE-2021-30887) | Logic Error | Cross-Site Access or Script Injection | 15.1 |

## Documents in the Browser

PDF files, saved websites and other files that open as a page.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145406](https://nvd.nist.gov/vuln/detail/CVE-2026-145406) | Not Published | Data Exposure | 26.7.4, 27.3 |
| [CVE-2026-86898](https://nvd.nist.gov/vuln/detail/CVE-2026-86898) | Logic Error | Cross-Site Access or Script Injection | 26.7.4, 27 |
| [CVE-2026-28871](https://nvd.nist.gov/vuln/detail/CVE-2026-28871) | Logic Error | Cross-Site Access or Script Injection | 18.7.7, 26.4 |
| [CVE-2024-44212](https://nvd.nist.gov/vuln/detail/CVE-2024-44212) | Website Isolation Error | Cross-Site Access or Script Injection | 18.1 |
| [CVE-2024-40857](https://nvd.nist.gov/vuln/detail/CVE-2024-40857) | Not Published | Cross-Site Access or Script Injection | 18 |
| [CVE-2024-40785](https://nvd.nist.gov/vuln/detail/CVE-2024-40785) | Not Published | Cross-Site Access or Script Injection | 16.7.9, 17.6 |
| [CVE-2023-32445](https://nvd.nist.gov/vuln/detail/CVE-2023-32445) | Not Published | Cross-Site Access or Script Injection | 15.7.8, 16.6 |
| [CVE-2023-32358](https://nvd.nist.gov/vuln/detail/CVE-2023-32358) | Type Confusion | Code Execution | 15.7.4, 16.4 |
| [CVE-2022-32922](https://nvd.nist.gov/vuln/detail/CVE-2022-32922) | Use After Free | Code Execution | 16.1 |

## Same-Origin Policy

Keeps websites separate, so that one cannot access another.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145424](https://nvd.nist.gov/vuln/detail/CVE-2026-145424) | Website Isolation Error | Cross-Site Access or Script Injection | 26.7.4, 27.3 |
| [CVE-2026-28861](https://nvd.nist.gov/vuln/detail/CVE-2026-28861) | Logic Error | Cross-Site Access or Script Injection | 18.7.7, 26.4 |
| [CVE-2025-31205](https://nvd.nist.gov/vuln/detail/CVE-2025-31205) | Not Published | Cross-Site Access or Script Injection | 18.5 |
| [CVE-2025-30466](https://nvd.nist.gov/vuln/detail/CVE-2025-30466) | Not Published | Cross-Site Access or Script Injection | 18.4 |
| [CVE-2024-23254](https://nvd.nist.gov/vuln/detail/CVE-2024-23254) | User Interface Error | Cross-Site Access or Script Injection | 17.4 |
| [CVE-2023-27954](https://nvd.nist.gov/vuln/detail/CVE-2023-27954) | Unprotected Data | Data Exposure | 15.7.4, 16.4 |
| [CVE-2022-46692](https://nvd.nist.gov/vuln/detail/CVE-2022-46692) | Logic Error | Cross-Site Access or Script Injection | 15.7.2, 16.2 |
| [CVE-2022-22637](https://nvd.nist.gov/vuln/detail/CVE-2022-22637) | Logic Error | Cross-Site Access or Script Injection | 15.4 |
| [CVE-2021-30890](https://nvd.nist.gov/vuln/detail/CVE-2021-30890) | Logic Error | Cross-Site Access or Script Injection | 15.1 |

## Apple Intelligence, On-device Intelligence, Vision, CloudAttestation and others

Runs AI features, such as writing help and recognizing what is in a picture.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-113915](https://nvd.nist.gov/vuln/detail/CVE-2026-113915) | MediaAnalysis | Race Condition | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-86987](https://nvd.nist.gov/vuln/detail/CVE-2026-86987) | Apple Intelligence | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-86955](https://nvd.nist.gov/vuln/detail/CVE-2026-86955) | Apple Intelligence | Permission Error | Data Exposure | 27 |
| [CVE-2026-86920](https://nvd.nist.gov/vuln/detail/CVE-2026-86920) | Apple Intelligence | Permission Error | Data Exposure | 26.7.2, 27 |
| [CVE-2026-84624](https://nvd.nist.gov/vuln/detail/CVE-2026-84624) | CoreML | Permission Error | File Access | 26.7, 27 |
| [CVE-2026-43813](https://nvd.nist.gov/vuln/detail/CVE-2026-43813) | CloudAttestation | Input Validation Error | Security Check Bypass | 26.6 |
| [CVE-2026-20657](https://nvd.nist.gov/vuln/detail/CVE-2026-20657) | Vision | Buffer Overflow | Crash or Denial of Service | 18.7.7, 26.4 |
| [CVE-2025-43439](https://nvd.nist.gov/vuln/detail/CVE-2025-43439) | On-device Intelligence | Unprotected Data | Data Exposure | 18.7.2, 26.1 |

## Calendar, Reminders

Stores appointments and reminders.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112678](https://nvd.nist.gov/vuln/detail/CVE-2026-112678) | Calendar | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112619](https://nvd.nist.gov/vuln/detail/CVE-2026-112619) | Calendar | Out-of-Bounds Write | Memory Corruption | 27.2 |
| [CVE-2026-65403](https://nvd.nist.gov/vuln/detail/CVE-2026-65403) | Reminders | Not Published | Data Exposure | 26.7, 27 |
| [CVE-2026-28872](https://nvd.nist.gov/vuln/detail/CVE-2026-28872) | Calendar | Denial of Service | Crash or Denial of Service | 18.7.9, 26.4 |
| [CVE-2025-30429](https://nvd.nist.gov/vuln/detail/CVE-2025-30429) | Calendar | File or Path Error | Sandbox Escape | 17.7.6, 18.4 |
| [CVE-2025-24212](https://nvd.nist.gov/vuln/detail/CVE-2025-24212) | Calendar | Not Published | Sandbox Escape | 17.7.6, 18.4 |
| [CVE-2024-54535](https://nvd.nist.gov/vuln/detail/CVE-2024-54535) | Calendar | File or Path Error | Data Exposure | 18.1 |
| [CVE-2023-27961](https://nvd.nist.gov/vuln/detail/CVE-2023-27961) | Calendar | Input Validation Error | Data Exposure | 15.7.4, 16.4 |

## LLVM, file, Dev Tools, Shell and others

Provides tools for developers and for the command line.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-84534](https://nvd.nist.gov/vuln/detail/CVE-2026-84534) | file_cmds | File or Path Error | File Access | 26.7, 27 |
| [CVE-2025-43186](https://nvd.nist.gov/vuln/detail/CVE-2025-43186) | afclip | Memory Error | Crash or Denial of Service | 18.6 |
| [CVE-2024-45306](https://nvd.nist.gov/vuln/detail/CVE-2024-45306) | Vim | Not Published | Memory Corruption | 18.2 |
| [CVE-2023-40419](https://nvd.nist.gov/vuln/detail/CVE-2023-40419) | Simulator | Not Published | Privilege Escalation | 17 |
| [CVE-2023-32397](https://nvd.nist.gov/vuln/detail/CVE-2023-32397) | Shell | Logic Error | File Access | 15.7.6 |
| [CVE-2023-32396](https://nvd.nist.gov/vuln/detail/CVE-2023-32396) | Dev Tools | Not Published | Privilege Escalation | 17 |
| [CVE-2022-48554](https://nvd.nist.gov/vuln/detail/CVE-2022-48554) | file | Not Published | Memory Disclosure | 17.4 |
| [CVE-2022-21658](https://nvd.nist.gov/vuln/detail/CVE-2022-21658) | LLVM | Race Condition | File Access | 15.4 |

## Quick Look, Printing, iWork

Opens, previews and prints documents and other files.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86925](https://nvd.nist.gov/vuln/detail/CVE-2026-86925) | Quick Look | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-65354](https://nvd.nist.gov/vuln/detail/CVE-2026-65354) | iWork | Permission Error | Sandbox Escape | 27 |
| [CVE-2026-43656](https://nvd.nist.gov/vuln/detail/CVE-2026-43656) | Quick Look | Out-of-Bounds Write | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-20688](https://nvd.nist.gov/vuln/detail/CVE-2026-20688) | Printing | File or Path Error | Sandbox Escape | 26.4 |
| [CVE-2025-46316](https://nvd.nist.gov/vuln/detail/CVE-2025-46316) | Quick Look | Out-of-Bounds Read | Memory Disclosure | 26.1 |
| [CVE-2025-46306](https://nvd.nist.gov/vuln/detail/CVE-2025-46306) | Quick Look | Out-of-Bounds Access | Memory Disclosure | 26 |
| [CVE-2024-40826](https://nvd.nist.gov/vuln/detail/CVE-2024-40826) | Printing | Unprotected Data | Data Exposure | 18 |
| [CVE-2022-42862](https://nvd.nist.gov/vuln/detail/CVE-2022-42862) | Printing | Not Published | Privacy Permission Bypass | 16.2 |

## Screen Time, Ask to Buy, Family Sharing, Parental Controls

Sets time limits and helps parents manage the devices of their family.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112616](https://nvd.nist.gov/vuln/detail/CVE-2026-112616) | Screen Time | Permission Error | Data Exposure | 27.2 |
| [CVE-2026-28855](https://nvd.nist.gov/vuln/detail/CVE-2026-28855) | Screen Time | Permission Error | Data Exposure | 26.3 |
| [CVE-2025-46277](https://nvd.nist.gov/vuln/detail/CVE-2025-46277) | Screen Time | Unprotected Data | Data Exposure | 26.2 |
| [CVE-2025-43538](https://nvd.nist.gov/vuln/detail/CVE-2025-43538) | Screen Time | Unprotected Data | Data Exposure | 18.7.3, 26.2 |
| [CVE-2025-24259](https://nvd.nist.gov/vuln/detail/CVE-2025-24259) | Parental Controls | Permission Error | Data Exposure | 17.7.7 |
| [CVE-2024-40795](https://nvd.nist.gov/vuln/detail/CVE-2024-40795) | Family Sharing | Unprotected Data | Data Exposure | 17.6 |
| [CVE-2023-38612](https://nvd.nist.gov/vuln/detail/CVE-2023-38612) | Ask to Buy | Not Published | Data Exposure | 16.7, 17 |
| [CVE-2023-23505](https://nvd.nist.gov/vuln/detail/CVE-2023-23505) | Screen Time | Unprotected Data | Data Exposure | 15.7.3, 16.3 |

## Pro Res

Records and plays ProRes, a video format for professional editing.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132434](https://nvd.nist.gov/vuln/detail/CVE-2026-132434) | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-43812](https://nvd.nist.gov/vuln/detail/CVE-2026-43812) | Use After Free | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2025-31245](https://nvd.nist.gov/vuln/detail/CVE-2025-31245) | Not Published | Crash or Denial of Service | 17.7.7, 18.5 |
| [CVE-2025-31234](https://nvd.nist.gov/vuln/detail/CVE-2025-31234) | Input Validation Error | Kernel Memory Access | 18.5 |
| [CVE-2024-44277](https://nvd.nist.gov/vuln/detail/CVE-2024-44277) | Memory Error | Kernel Memory Access | 18.1 |
| [CVE-2023-42873](https://nvd.nist.gov/vuln/detail/CVE-2023-42873) | Out-of-Bounds Access | Kernel Code Execution | 16.7.2, 17.1 |
| [CVE-2023-42841](https://nvd.nist.gov/vuln/detail/CVE-2023-42841) | Memory Error | Kernel Code Execution | 16.7.2, 17.1 |
| [CVE-2023-41063](https://nvd.nist.gov/vuln/detail/CVE-2023-41063) | Memory Error | Kernel Code Execution | 16.7, 17 |

## Share Sheet, Synapse, Clipboard, LinkPresentation

Passes text, pictures, links and files from one app to another.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112621](https://nvd.nist.gov/vuln/detail/CVE-2026-112621) | LinkPresentation | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-28866](https://nvd.nist.gov/vuln/detail/CVE-2026-28866) | Clipboard | File or Path Error | Data Exposure | 18.7.7, 26.4 |
| [CVE-2025-30438](https://nvd.nist.gov/vuln/detail/CVE-2025-30438) | Share Sheet | Permission Error | Camera, Microphone or Input Capture | 18.4 |
| [CVE-2024-23242](https://nvd.nist.gov/vuln/detail/CVE-2024-23242) | Synapse | Unprotected Data | Data Exposure | 17.4 |
| [CVE-2024-23231](https://nvd.nist.gov/vuln/detail/CVE-2024-23231) | Share Sheet | Unprotected Data | Data Exposure | 16.7.6, 17.4 |
| [CVE-2023-42878](https://nvd.nist.gov/vuln/detail/CVE-2023-42878) | Share Sheet | Unprotected Data | Data Exposure | 17.1 |
| [CVE-2023-41070](https://nvd.nist.gov/vuln/detail/CVE-2023-41070) | Share Sheet | Logic Error | Data Exposure | 16.7, 17 |
| [CVE-2023-32432](https://nvd.nist.gov/vuln/detail/CVE-2023-32432) | Share Sheet | Unprotected Data | Data Exposure | 16.5 |

## Frames (iframes)

Show another website inside a page and keep the two separate.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145416](https://nvd.nist.gov/vuln/detail/CVE-2026-145416) | Logic Error | Cross-Site Access or Script Injection | 27.3 |
| [CVE-2026-64728](https://nvd.nist.gov/vuln/detail/CVE-2026-64728) | Website Isolation Error | Cross-Site Access or Script Injection | 26.6 |
| [CVE-2024-44187](https://nvd.nist.gov/vuln/detail/CVE-2024-44187) | Website Isolation Error | Cross-Site Access or Script Injection | 18 |
| [CVE-2024-44155](https://nvd.nist.gov/vuln/detail/CVE-2024-44155) | Input Validation Error | Cross-Site Access or Script Injection | 17.7.1, 18 |
| [CVE-2023-40397](https://nvd.nist.gov/vuln/detail/CVE-2023-40397) | Not Published | Cross-Site Access or Script Injection | 16.6 |
| [CVE-2023-38572](https://nvd.nist.gov/vuln/detail/CVE-2023-38572) | Not Published | Cross-Site Access or Script Injection | 15.7.8, 16.6 |
| [CVE-2023-27932](https://nvd.nist.gov/vuln/detail/CVE-2023-27932) | Not Published | Cross-Site Access or Script Injection | 16.4 |
| [CVE-2022-0108](https://nvd.nist.gov/vuln/detail/CVE-2022-0108) | Website Isolation Error | Data Exposure | 16.3 |

## Face ID, BiometricKit, Biometric Authentication, Stolen Device Protection and others

Uses Face ID or Touch ID to protect the device, apps and important settings.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-28895](https://nvd.nist.gov/vuln/detail/CVE-2026-28895) | App Protection | Not Published | Lock Screen or Physical Access | 26.4 |
| [CVE-2025-46286](https://nvd.nist.gov/vuln/detail/CVE-2025-46286) | BiometricKit | Logic Error | Lock Screen or Physical Access | 26.2 |
| [CVE-2025-43422](https://nvd.nist.gov/vuln/detail/CVE-2025-43422) | Stolen Device Protection | Not Published | Lock Screen or Physical Access | 26.1 |
| [CVE-2025-24237](https://nvd.nist.gov/vuln/detail/CVE-2025-24237) | BiometricKit | Buffer Overflow | Crash or Denial of Service | 17.7.6, 18.4 |
| [CVE-2024-44136](https://nvd.nist.gov/vuln/detail/CVE-2024-44136) | Face ID | Not Published | Lock Screen or Physical Access | 17.5 |
| [CVE-2023-41232](https://nvd.nist.gov/vuln/detail/CVE-2023-41232) | Biometric Authentication | Out-of-Bounds Read | Kernel Memory Access | 16.7, 17 |
| [CVE-2023-41069](https://nvd.nist.gov/vuln/detail/CVE-2023-41069) | Face ID | Authentication Error | Security Check Bypass | 17 |

## Music, MediaLibrary, Apple TV, Podcasts and others

Plays music, podcasts, films and series and opens books.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-84615](https://nvd.nist.gov/vuln/detail/CVE-2026-84615) | Music | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2026-43811](https://nvd.nist.gov/vuln/detail/CVE-2026-43811) | Books | Race Condition | File Access | 18.7.10, 26.6 |
| [CVE-2023-41986](https://nvd.nist.gov/vuln/detail/CVE-2023-41986) | Music | Not Published | File Access | 17 |
| [CVE-2023-32408](https://nvd.nist.gov/vuln/detail/CVE-2023-32408) | TV App | Cache Error | Data Exposure | 15.7.6, 16.5 |
| [CVE-2023-27942](https://nvd.nist.gov/vuln/detail/CVE-2023-27942) | Podcasts | Not Published | Data Exposure | 16.4 |
| [CVE-2022-32909](https://nvd.nist.gov/vuln/detail/CVE-2022-32909) | Apple TV | Cache Error | Data Exposure | 16 |
| [CVE-2022-32908](https://nvd.nist.gov/vuln/detail/CVE-2022-32908) | MediaLibrary | Memory Error | Privilege Escalation | 15.7, 16 |

## Page Content (DOM)

Lets scripts read and change a website and react to taps.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132512](https://nvd.nist.gov/vuln/detail/CVE-2026-132512) † | Out-of-Bounds Write | Memory Corruption | 27.3 |
| [CVE-2026-64787](https://nvd.nist.gov/vuln/detail/CVE-2026-64787) | Use After Free | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-28942](https://nvd.nist.gov/vuln/detail/CVE-2026-28942) | Use After Free | Crash or Denial of Service | 26.5 |
| [CVE-2024-54534](https://nvd.nist.gov/vuln/detail/CVE-2024-54534) † | Memory Error | Memory Corruption | 17.7.6, 18.2 |
| [CVE-2024-27856](https://nvd.nist.gov/vuln/detail/CVE-2024-27856) † | Not Published | Code Execution | 16.7.8, 17.5 |
| [CVE-2022-22628](https://nvd.nist.gov/vuln/detail/CVE-2022-22628) † | Use After Free | Code Execution | 15.4 |
| [CVE-2022-22610](https://nvd.nist.gov/vuln/detail/CVE-2022-22610) | Memory Error | Code Execution | 15.4 |

## File Access

Limits websites to the files that you choose for them.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132452](https://nvd.nist.gov/vuln/detail/CVE-2026-132452) | Logic Error | Data Exposure | 27.3 |
| [CVE-2026-43821](https://nvd.nist.gov/vuln/detail/CVE-2026-43821) | Permission Error | File Access | 18.7.10, 26.6 |
| [CVE-2026-43732](https://nvd.nist.gov/vuln/detail/CVE-2026-43732) | File or Path Error | Data Exposure | 26.5.2 |
| [CVE-2026-28962](https://nvd.nist.gov/vuln/detail/CVE-2026-28962) | Permission Error | Data Exposure | 18.7.9, 26.5 |
| [CVE-2026-20691](https://nvd.nist.gov/vuln/detail/CVE-2026-20691) | Permission Error | Data Exposure | 26.4 |
| [CVE-2025-24143](https://nvd.nist.gov/vuln/detail/CVE-2025-24143) | Permission Error | Data Exposure | 18.3 |
| [CVE-2024-23280](https://nvd.nist.gov/vuln/detail/CVE-2024-23280) | Input Validation Error | Data Exposure | 17.4 |

## Web Inspector

Shows developers how a website works and helps them find errors.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2025-43511](https://nvd.nist.gov/vuln/detail/CVE-2025-43511) | Use After Free | Crash or Denial of Service | 18.7.2, 26.2 |
| [CVE-2025-24150](https://nvd.nist.gov/vuln/detail/CVE-2025-24150) | Unprotected Data | Cross-Site Access or Script Injection | 18.3 |
| [CVE-2024-27820](https://nvd.nist.gov/vuln/detail/CVE-2024-27820) † | Memory Error | Code Execution | 16.7.8, 17.5 |
| [CVE-2023-38133](https://nvd.nist.gov/vuln/detail/CVE-2023-38133) | Not Published | Data Exposure | 15.7.8, 16.6 |
| [CVE-2023-28201](https://nvd.nist.gov/vuln/detail/CVE-2023-28201) | Not Published | Code Execution | 15.7.4, 16.4 |
| [CVE-2022-42863](https://nvd.nist.gov/vuln/detail/CVE-2022-42863) | Memory Error | Code Execution | 16.2 |
| [CVE-2022-42823](https://nvd.nist.gov/vuln/detail/CVE-2022-42823) | Type Confusion | Code Execution | 16.1 |

## Secure Exclaves, Always-On Processor, RTKit

Runs small systems that work apart from the rest of iOS.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | Memory Error | Security Check Bypass | 16.7.8, 17.4 |
| [CVE-2026-145421](https://nvd.nist.gov/vuln/detail/CVE-2026-145421) | Secure Exclaves | Permission Error | Privilege Escalation | 26.7.4, 27.3 |
| [CVE-2026-145402](https://nvd.nist.gov/vuln/detail/CVE-2026-145402) | Secure Exclaves | Memory Error | Security Check Bypass | 26.7.4, 27.3 |
| [CVE-2026-145399](https://nvd.nist.gov/vuln/detail/CVE-2026-145399) | Always-On Processor | Buffer Overflow | Memory Corruption | 27.3 |
| [CVE-2026-145396](https://nvd.nist.gov/vuln/detail/CVE-2026-145396) | Secure Exclaves | Integer Overflow | Security Check Bypass | 26.7.4, 27.3 |
| [CVE-2026-132547](https://nvd.nist.gov/vuln/detail/CVE-2026-132547) | Always-On Processor | Authentication Error | Network Interception | 27.3 |

## Accelerate Framework, Accelerate

Does fast calculations, for example on images and signals.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86971](https://nvd.nist.gov/vuln/detail/CVE-2026-86971) | Accelerate Framework | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 |
| [CVE-2026-86918](https://nvd.nist.gov/vuln/detail/CVE-2026-86918) | Accelerate Framework | Out-of-Bounds Write | Crash or Denial of Service | 27 |
| [CVE-2026-86882](https://nvd.nist.gov/vuln/detail/CVE-2026-86882) | Accelerate Framework | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 |
| [CVE-2026-28991](https://nvd.nist.gov/vuln/detail/CVE-2026-28991) | Accelerate | Out-of-Bounds Read | Crash or Denial of Service | 26.5 |
| [CVE-2022-42795](https://nvd.nist.gov/vuln/detail/CVE-2022-42795) | Accelerate Framework | Denial of Service | Code Execution | 16 |
| [CVE-2022-22633](https://nvd.nist.gov/vuln/detail/CVE-2022-22633) | Accelerate Framework | Memory Error | Code Execution | 15.4 |

## Power Services, Power Management, Power Manager

Manages battery use, charging and sleep of the device.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112681](https://nvd.nist.gov/vuln/detail/CVE-2026-112681) | Power Management | Permission Error | Data Exposure | 26.7.2, 27.2 |
| [CVE-2026-112674](https://nvd.nist.gov/vuln/detail/CVE-2026-112674) | Power Services | Permission Error | Privilege Escalation | 26.7.4 |
| [CVE-2026-84623](https://nvd.nist.gov/vuln/detail/CVE-2026-84623) | Power Management | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2025-24173](https://nvd.nist.gov/vuln/detail/CVE-2025-24173) | Power Services | Permission Error | Sandbox Escape | 17.7.6, 18.4 |
| [CVE-2024-27791](https://nvd.nist.gov/vuln/detail/CVE-2024-27791) | Power Manager | Not Published | Memory Corruption | 16.7.5, 17.3 |
| [CVE-2023-42977](https://nvd.nist.gov/vuln/detail/CVE-2023-42977) | Power Services | File or Path Error | Sandbox Escape | 17 |

## Safari Extensions

Add functions to Safari, for example ad blockers.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-43704](https://nvd.nist.gov/vuln/detail/CVE-2026-43704) | Use After Free | Crash or Denial of Service | 26.5.2 |
| [CVE-2026-20676](https://nvd.nist.gov/vuln/detail/CVE-2026-20676) | Not Published | Data Exposure | 26.3 |
| [CVE-2025-31184](https://nvd.nist.gov/vuln/detail/CVE-2025-31184) | Permission Error | Privacy Permission Bypass | 18.4 |
| [CVE-2025-24192](https://nvd.nist.gov/vuln/detail/CVE-2025-24192) | Website Isolation Error | Data Exposure | 18.4 |
| [CVE-2022-32868](https://nvd.nist.gov/vuln/detail/CVE-2022-32868) | Logic Error | Data Exposure | 15.7, 16 |
| [CVE-2022-32784](https://nvd.nist.gov/vuln/detail/CVE-2022-32784) | User Interface Error | Data Exposure | 15.6 |

## WebRTC

Makes voice and video calls possible in the browser.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-65390](https://nvd.nist.gov/vuln/detail/CVE-2026-65390) † | Integer Overflow | Memory Corruption | 26.6.1 |
| [CVE-2026-64719](https://nvd.nist.gov/vuln/detail/CVE-2026-64719) † | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10, 26.6 |
| [CVE-2026-43746](https://nvd.nist.gov/vuln/detail/CVE-2026-43746) † | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2026-43718](https://nvd.nist.gov/vuln/detail/CVE-2026-43718) † | Buffer Overflow | Crash or Denial of Service | 26.5.2 |
| [CVE-2026-43717](https://nvd.nist.gov/vuln/detail/CVE-2026-43717) † | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2026-28979](https://nvd.nist.gov/vuln/detail/CVE-2026-28979) † | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10, 26.5.2 |

## Website Storage

Keeps data of websites on the device, for example with IndexedDB.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132521](https://nvd.nist.gov/vuln/detail/CVE-2026-132521) † | Use After Free | Memory Corruption | 27.3 |
| [CVE-2026-64779](https://nvd.nist.gov/vuln/detail/CVE-2026-64779) | Memory Error | Crash or Denial of Service | 18.7.10, 26.6.1 |
| [CVE-2026-43721](https://nvd.nist.gov/vuln/detail/CVE-2026-43721) | Not Published | Unauthorized Action | 26.5.2 |
| [CVE-2022-32833](https://nvd.nist.gov/vuln/detail/CVE-2022-32833) | File or Path Error | Data Exposure | 16 |
| [CVE-2022-26709](https://nvd.nist.gov/vuln/detail/CVE-2022-26709) | Use After Free | Code Execution | 15.5 |
| [CVE-2022-22594](https://nvd.nist.gov/vuln/detail/CVE-2022-22594) | Website Isolation Error | Data Exposure | 15.3 |

## Camera, Continuity Camera, Image Capture

Lets apps use the built-in camera and connected cameras.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86878](https://nvd.nist.gov/vuln/detail/CVE-2026-86878) | Camera | Permission Error | Data Exposure | 27 |
| [CVE-2026-64756](https://nvd.nist.gov/vuln/detail/CVE-2026-64756) | Image Capture | File or Path Error | Data Exposure | 27 |
| [CVE-2025-43450](https://nvd.nist.gov/vuln/detail/CVE-2025-43450) | Camera | Logic Error | Data Exposure | 18.7.2, 26.1 |
| [CVE-2023-23543](https://nvd.nist.gov/vuln/detail/CVE-2023-23543) | Camera | Permission Error | Data Exposure | 15.7.4, 16.4 |
| [CVE-2021-30903](https://nvd.nist.gov/vuln/detail/CVE-2021-30903) | Continuity Camera | Input Validation Error | Code Execution | 15.1 |

## HomeKit, Home, Thread

Connects and controls smart home devices, such as lights and locks.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112596](https://nvd.nist.gov/vuln/detail/CVE-2026-112596) | HomeKit | Integer Overflow | Crash or Denial of Service | 27.2 |
| [CVE-2026-112595](https://nvd.nist.gov/vuln/detail/CVE-2026-112595) | Thread | Authentication Error | Security Check Bypass | 27.2 |
| [CVE-2026-86978](https://nvd.nist.gov/vuln/detail/CVE-2026-86978) | HomeKit | Not Published | Data Exposure | 27.2 |
| [CVE-2022-32855](https://nvd.nist.gov/vuln/detail/CVE-2022-32855) | Home | Logic Error | Lock Screen or Physical Access | 15.6 |
| [CVE-2022-22588](https://nvd.nist.gov/vuln/detail/CVE-2022-22588) | HomeKit | Denial of Service | Crash or Denial of Service | 15.2.1 |

## Screenshots, Markup, ReplayKit

Takes and edits screenshots and screen recordings.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-112547](https://nvd.nist.gov/vuln/detail/CVE-2026-112547) | ReplayKit | Type Confusion | Data Exposure | 27.2 |
| [CVE-2026-28963](https://nvd.nist.gov/vuln/detail/CVE-2026-28963) | Screenshots | Unprotected Data | Lock Screen or Physical Access | 26.5 |
| [CVE-2026-20682](https://nvd.nist.gov/vuln/detail/CVE-2026-20682) | Screenshots | Logic Error | Data Exposure | 18.7.5, 26.3 |
| [CVE-2024-27803](https://nvd.nist.gov/vuln/detail/CVE-2024-27803) | Screenshots | Permission Error | Lock Screen or Physical Access | 17.5 |
| [CVE-2022-22622](https://nvd.nist.gov/vuln/detail/CVE-2022-22622) | Markup | Not Published | Lock Screen or Physical Access | 15.4 |

## Automation, RepairKit, System, Filters and others

Parts of iOS for which Hisn has no description yet.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-132387](https://nvd.nist.gov/vuln/detail/CVE-2026-132387) | mBoot | Unprotected Data | Lock Screen or Physical Access | 26.7.4, 27.2 |
| [CVE-2026-43688](https://nvd.nist.gov/vuln/detail/CVE-2026-43688) | Filters | Memory Error | Crash or Denial of Service | 27 |
| [CVE-2025-43347](https://nvd.nist.gov/vuln/detail/CVE-2025-43347) | System | Input Validation Error | Other | 26 |
| [CVE-2025-24095](https://nvd.nist.gov/vuln/detail/CVE-2025-24095) | RepairKit | Permission Error | Privacy Permission Bypass | 18.4 |
| [CVE-2023-42952](https://nvd.nist.gov/vuln/detail/CVE-2023-42952) | Automation | Not Published | Data Exposure | 17.1 |

## Watch App, Face Gallery, WorkoutKit

Manages a paired Apple Watch, for example its watch faces and workouts.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-86904](https://nvd.nist.gov/vuln/detail/CVE-2026-86904) | Watch App | Unprotected Data | Data Exposure | 26.7, 27 |
| [CVE-2026-64755](https://nvd.nist.gov/vuln/detail/CVE-2026-64755) | WorkoutKit | Permission Error | Data Exposure | 18.7.10, 26.6 |
| [CVE-2026-28938](https://nvd.nist.gov/vuln/detail/CVE-2026-28938) | Watch App | Unprotected Data | Data Exposure | 26.6 |
| [CVE-2024-54512](https://nvd.nist.gov/vuln/detail/CVE-2024-54512) | Face Gallery | Not Published | Data Exposure | 18.2 |
| [CVE-2022-32835](https://nvd.nist.gov/vuln/detail/CVE-2022-32835) | Watch App | Permission Error | Data Exposure | 16 |

## Cookies

Keep you signed in and remember your settings on websites.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2024-44309](https://nvd.nist.gov/vuln/detail/CVE-2024-44309) | Website Isolation Error | Cross-Site Access or Script Injection | 17.7.2, 18.1.1 |
| [CVE-2026-43708](https://nvd.nist.gov/vuln/detail/CVE-2026-43708) | Input Validation Error | Cross-Site Access or Script Injection | 18.7.10, 26.5.2 |
| [CVE-2026-28958](https://nvd.nist.gov/vuln/detail/CVE-2026-28958) | Unprotected Data | Data Exposure | 18.7.10, 26.5 |
| [CVE-2024-54467](https://nvd.nist.gov/vuln/detail/CVE-2024-54467) | Website Isolation Error | Cross-Site Access or Script Injection | 18 |
| [CVE-2022-22662](https://nvd.nist.gov/vuln/detail/CVE-2022-22662) | Website Isolation Error | Data Exposure | 15.4 |

## WebKit Processes

Handle websites, the network and graphics in separate processes.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-43725](https://nvd.nist.gov/vuln/detail/CVE-2026-43725) | Input Validation Error | Web Sandbox Escape | 18.7.10, 26.5.2 |
| [CVE-2026-28859](https://nvd.nist.gov/vuln/detail/CVE-2026-28859) | Memory Error | Web Sandbox Escape | 26.4 |
| [CVE-2025-43368](https://nvd.nist.gov/vuln/detail/CVE-2025-43368) | Use After Free | Crash or Denial of Service | 26 |
| [CVE-2023-41983](https://nvd.nist.gov/vuln/detail/CVE-2023-41983) | Memory Error | Crash or Denial of Service | 16.7.2, 17.1 |
| [CVE-2023-39434](https://nvd.nist.gov/vuln/detail/CVE-2023-39434) † | Use After Free | Code Execution | 17 |

## Regular Expressions

Let website scripts find and replace text patterns.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2023-28204](https://nvd.nist.gov/vuln/detail/CVE-2023-28204) | Out-of-Bounds Read | Data Exposure | 15.7.6, 16.5 |
| [CVE-2026-28904](https://nvd.nist.gov/vuln/detail/CVE-2026-28904) | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2026-28847](https://nvd.nist.gov/vuln/detail/CVE-2026-28847) | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 |
| [CVE-2024-44244](https://nvd.nist.gov/vuln/detail/CVE-2024-44244) | Memory Error | Crash or Denial of Service | 18.1 |
| [CVE-2023-42852](https://nvd.nist.gov/vuln/detail/CVE-2023-42852) † | Logic Error | Code Execution | 16.7.2, 17.1 |

## iCloud Private Relay

Hides your IP address and DNS queries while you browse in Safari.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145443](https://nvd.nist.gov/vuln/detail/CVE-2026-145443) | Unprotected Data | Data Exposure | 27.3.1 |
| [CVE-2026-65352](https://nvd.nist.gov/vuln/detail/CVE-2026-65352) | Unprotected Data | Data Exposure | 26.6.1 |
| [CVE-2025-43376](https://nvd.nist.gov/vuln/detail/CVE-2025-43376) | Logic Error | Data Exposure | 18.7.7, 26 |
| [CVE-2024-44246](https://nvd.nist.gov/vuln/detail/CVE-2024-44246) | Unprotected Data | Data Exposure | 17.7.3, 18.2 |
| [CVE-2023-40385](https://nvd.nist.gov/vuln/detail/CVE-2023-40385) | Not Published | Data Exposure | 17 |

## Streams

Let website scripts process data piece by piece while it loads.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-113949](https://nvd.nist.gov/vuln/detail/CVE-2026-113949) † | Type Confusion | Memory Corruption | 26.7.2, 27.2 |
| [CVE-2026-112702](https://nvd.nist.gov/vuln/detail/CVE-2026-112702) | Type Confusion | Crash or Denial of Service | 26.7.4, 27.2 |
| [CVE-2026-43705](https://nvd.nist.gov/vuln/detail/CVE-2026-43705) † | Type Confusion | Memory Corruption | 18.7.10, 26.5.2 |
| [CVE-2023-23518](https://nvd.nist.gov/vuln/detail/CVE-2023-23518) † | Memory Error | Code Execution | 16.3 |
| [CVE-2023-23517](https://nvd.nist.gov/vuln/detail/CVE-2023-23517) † | Memory Error | Code Execution | 16.3 |

## SVG

Draws sharp graphics such as logos and icons on websites.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-132509](https://nvd.nist.gov/vuln/detail/CVE-2026-132509) † | Out-of-Bounds Read | Memory Corruption | 27.3 |
| [CVE-2026-65341](https://nvd.nist.gov/vuln/detail/CVE-2026-65341) † | Memory Error | Memory Corruption | 18.7.10, 26.6.1 |
| [CVE-2023-42883](https://nvd.nist.gov/vuln/detail/CVE-2023-42883) | Memory Error | Crash or Denial of Service | 16.7.3, 17.2 |
| [CVE-2023-40414](https://nvd.nist.gov/vuln/detail/CVE-2023-40414) † | Use After Free | Code Execution | 17 |
| [CVE-2014-1745](https://nvd.nist.gov/vuln/detail/CVE-2014-1745) | Not Published | Memory Disclosure | 16.4 |

## Accessibility of Websites

Describes websites to VoiceOver and other assistive features.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2023-42970](https://nvd.nist.gov/vuln/detail/CVE-2023-42970) † | Use After Free | Code Execution | 17 |
| [CVE-2023-42875](https://nvd.nist.gov/vuln/detail/CVE-2023-42875) † | Memory Error | Code Execution | 17 |
| [CVE-2023-32359](https://nvd.nist.gov/vuln/detail/CVE-2023-32359) | Unprotected Data | Data Exposure | 16.7.2, 17 |
| [CVE-2022-26710](https://nvd.nist.gov/vuln/detail/CVE-2022-26710) † | Use After Free | Code Execution | 15.5 |

## Clipboard and Drag and Drop

Move text, pictures and files between websites and apps.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-43727](https://nvd.nist.gov/vuln/detail/CVE-2026-43727) | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 |
| [CVE-2026-43713](https://nvd.nist.gov/vuln/detail/CVE-2026-43713) | Permission Error | Data Exposure | 26.5.2 |
| [CVE-2023-38597](https://nvd.nist.gov/vuln/detail/CVE-2023-38597) | Not Published | Code Execution | 15.7.8, 16.6 |
| [CVE-2022-42824](https://nvd.nist.gov/vuln/detail/CVE-2022-42824) | Logic Error | Data Exposure | 16.1 |

## Downloads

Save files from websites on the device.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-43701](https://nvd.nist.gov/vuln/detail/CVE-2026-43701) | Not Published | Web Sandbox Escape | 18.7.10, 26.5.2 |
| [CVE-2026-28971](https://nvd.nist.gov/vuln/detail/CVE-2026-28971) | User Interface Error | Cross-Site Access or Script Injection | 26.5 |
| [CVE-2025-24167](https://nvd.nist.gov/vuln/detail/CVE-2025-24167) | Not Published | Other | 18.4 |
| [CVE-2024-44259](https://nvd.nist.gov/vuln/detail/CVE-2024-44259) | Not Published | Unauthorized Action | 17.7.1, 18.1 |

## Network Requests

Load pages, pictures and other data from the internet.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-64753](https://nvd.nist.gov/vuln/detail/CVE-2026-64753) | Permission Error | Data Exposure | 27 |
| [CVE-2025-43227](https://nvd.nist.gov/vuln/detail/CVE-2025-43227) | Not Published | Data Exposure | 18.6 |
| [CVE-2023-42890](https://nvd.nist.gov/vuln/detail/CVE-2023-42890) | Memory Error | Code Execution | 17.2 |
| [CVE-2023-38592](https://nvd.nist.gov/vuln/detail/CVE-2023-38592) | Logic Error | Code Execution | 16.6 |

## Web Sandbox

Limits what WebKit can access on the device while it handles websites.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-113897](https://nvd.nist.gov/vuln/detail/CVE-2026-113897) | Not Published | Web Sandbox Escape | 27.2 |
| [CVE-2025-43495](https://nvd.nist.gov/vuln/detail/CVE-2025-43495) | Not Published | Camera, Microphone or Input Capture | 18.7.2, 26.1 |
| [CVE-2024-23206](https://nvd.nist.gov/vuln/detail/CVE-2024-23206) | Permission Error | Data Exposure | 16.7.5, 17.3 |
| [CVE-2022-32892](https://nvd.nist.gov/vuln/detail/CVE-2022-32892) | Permission Error | Sandbox Escape | 15.7, 16 |

## dyld

Loads the code of apps and their libraries (dylibs) when they start.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | Memory Error | Code Execution | 26.3 |
| [CVE-2024-40815](https://nvd.nist.gov/vuln/detail/CVE-2024-40815) | Race Condition | Security Check Bypass | 17.6 |
| [CVE-2022-46720](https://nvd.nist.gov/vuln/detail/CVE-2022-46720) | Integer Overflow | Sandbox Escape | 16.2 |

## Core Location, CoreRoutine, CoreMotion

Finds out where the device is and how it moves.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2026-43737](https://nvd.nist.gov/vuln/detail/CVE-2026-43737) | CoreMotion | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2025-24102](https://nvd.nist.gov/vuln/detail/CVE-2025-24102) | CoreRoutine | Not Published | Data Exposure | 17.7.4 |
| [CVE-2023-32399](https://nvd.nist.gov/vuln/detail/CVE-2023-32399) | Core Location | Cache Error | Data Exposure | 16.5 |

## NSSpellChecker, Spell Check, Text Input

Helps with typing through suggestions and spell checking.

| CVE | Component | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| [CVE-2025-43452](https://nvd.nist.gov/vuln/detail/CVE-2025-43452) | Text Input | Lock Screen Error | Lock Screen or Physical Access | 26.1 |
| [CVE-2025-43190](https://nvd.nist.gov/vuln/detail/CVE-2025-43190) | Spell Check | File or Path Error | Data Exposure | 26 |
| [CVE-2024-23223](https://nvd.nist.gov/vuln/detail/CVE-2024-23223) | NSSpellChecker | Unprotected Data | Data Exposure | 17.3 |

## Camera, Microphone and Sensors

Websites can use them after you allow it.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-43731](https://nvd.nist.gov/vuln/detail/CVE-2026-43731) | Use After Free | Memory Corruption | 18.7.10, 26.5.2 |
| [CVE-2025-31192](https://nvd.nist.gov/vuln/detail/CVE-2025-31192) | Not Published | Data Exposure | 18.4 |
| [CVE-2024-23271](https://nvd.nist.gov/vuln/detail/CVE-2024-23271) | Logic Error | Cross-Site Access or Script Injection | 17.3 |

## Website Filters

Warn you about fraudulent websites or block restricted ones.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-86897](https://nvd.nist.gov/vuln/detail/CVE-2026-86897) | Permission Error | Data Exposure | 26.7, 27 |
| [CVE-2025-24154](https://nvd.nist.gov/vuln/detail/CVE-2025-24154) | Out-of-Bounds Write | Kernel Memory Access | 18.3 |
| [CVE-2024-44206](https://nvd.nist.gov/vuln/detail/CVE-2024-44206) | Logic Error | Security Check Bypass | 17.6 |

## Animations

Move and fade elements on websites.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-145410](https://nvd.nist.gov/vuln/detail/CVE-2026-145410) † | Use After Free | Memory Corruption | 26.7.4, 27.3 |
| [CVE-2026-112655](https://nvd.nist.gov/vuln/detail/CVE-2026-112655) † | Use After Free | Code Execution | 26.7.2, 27.2 |

## Canvas

Lets websites draw graphics with scripts, on the page or in the background.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-112637](https://nvd.nist.gov/vuln/detail/CVE-2026-112637) † | Use After Free | Code Execution | 27.2 |
| [CVE-2026-43720](https://nvd.nist.gov/vuln/detail/CVE-2026-43720) | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 |

## Form Fields

Show text boxes, lists, suggestions and file pickers on websites.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-112666](https://nvd.nist.gov/vuln/detail/CVE-2026-112666) | Use After Free | Crash or Denial of Service | 27.2 |
| [CVE-2025-43228](https://nvd.nist.gov/vuln/detail/CVE-2025-43228) | User Interface Error | Spoofing | 18.6 |

## RPAC

Checks that memory addresses are unchanged before use (Pointer Authentication).

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2025-31201](https://nvd.nist.gov/vuln/detail/CVE-2025-31201) | Not Published | Security Check Bypass | 18.4.1 |

## Wallet

Stores payment cards, tickets, keys and IDs.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| [CVE-2026-84490](https://nvd.nist.gov/vuln/detail/CVE-2026-84490) | Not Published | Lock Screen or Physical Access | 27 |

## WebGPU

Lets websites use the graphics chip for 3D graphics and calculations.

| CVE | Bug | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2023-32409](https://nvd.nist.gov/vuln/detail/CVE-2023-32409) | Out-of-Bounds Access | Web Sandbox Escape | 15.7.8, 16.5 |
