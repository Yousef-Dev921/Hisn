// Hisn - structural validators for untrusted media, run before the system decoder.
// Pure C11 + libc. No allocation, no globals, thread-safe, < 32 KiB of stack.
//
// Policy: data that is truncated, of another type, or that the real decoder is certain to
// refuse harmlessly returns HISN_OK. The malformations below are rejected, and so is an
// inspected file that needs more work than the fixed budget (HISN_REJECT_LIMITS): real
// files stay far below it, and running out must never let a file through unchecked.
#ifndef HISN_VERIFY_H
#define HISN_VERIFY_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
    HISN_OK = 0,
    HISN_REJECT_WEBP_HUFFMAN,    // CVE-2023-4863: over-subscribed / incomplete VP8L prefix code
    HISN_REJECT_DNG_COMPONENTS,  // CVE-2025-43300: SamplesPerPixel > lossless-JPEG component count
    HISN_REJECT_TTF_ADJUST,      // CVE-2023-41990: undocumented ADJUST opcodes 0x8F / 0x90
    HISN_REJECT_TYPE,            // never returned here; for callers that enforce a type allow-list
    HISN_REJECT_LIMITS           // work budget exhausted: could not be fully checked
} hisn_verdict;

typedef enum {
    HISN_T_UNKNOWN = 0,
    HISN_T_JPEG, HISN_T_PNG, HISN_T_GIF, HISN_T_HEIF, HISN_T_WEBP, HISN_T_TIFF_DNG,
    HISN_T_BMP, HISN_T_ICO, HISN_T_PSD, HISN_T_EXR, HISN_T_PDF, HISN_T_JP2, HISN_T_KTX,
    HISN_T_PVR, HISN_T_ASTC, HISN_T_TTF, HISN_T_OTF, HISN_T_TTC, HISN_T_WOFF, HISN_T_WOFF2,
    HISN_T_ICNS, HISN_T_HDR, HISN_T_JXL
} hisn_type;

// Content sniffing only; file names and MIME types are never trusted.
hisn_type hisn_sniff(const uint8_t *data, size_t size);
// WebP and TIFF/DNG are inspected; every other type returns HISN_OK right after sniffing.
hisn_verdict hisn_verify_image(const uint8_t *data, size_t size);
// TrueType / OpenType / TTC. WOFF and WOFF2 are compressed and are NOT inspected.
hisn_verdict hisn_verify_font(const uint8_t *data, size_t size);
const char *hisn_verdict_name(hisn_verdict v);

#ifdef __cplusplus
}
#endif
#endif
