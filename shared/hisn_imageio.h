// ImageIO protection shared by HisnWeb and HisnMedia.
#pragma once
#include "hisn_policy.h"
#include <CoreFoundation/CoreFoundation.h>
#include <stdint.h>
typedef struct { int types;      /* 1 applied, 0 off, -1 API missing, -2 refused, 2 not set by Hisn */
                 int hooks;      /* number of ImageIO entry points guarded */
                 uint32_t rejected; } hisn_imageio_state;
extern hisn_imageio_state hisn_imageio;
// True for a WebP, TIFF or DNG file with a malformed structure; counts it as rejected.
bool hisn_imageio_bad_url(CFURLRef u);
// allow_jp2: some image CDNs still send JPEG 2000 to Safari, so web pages keep it below level 3.
void hisn_imageio_protect(const hisn_policy *p, bool allow_jp2);
