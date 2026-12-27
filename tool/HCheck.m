#import "HUtil.h"
#import "../shared/hisn_verify.h"

int HCmdCheck(BOOL json, NSArray<NSString *> *files) {
    NSMutableArray *rows = [NSMutableArray array];
    BOOL rejected = NO, unreadable = NO;
    for (NSString *f in files) @autoreleasepool {
        NSString *e = nil, *verdict, *text;
        NSData *d = HReadFile(f, 256 << 20, &e);
        const uint8_t *b = d.bytes;
        hisn_type t = d.length ? hisn_sniff(b, d.length) : HISN_T_UNKNOWN;
        BOOL image = t == HISN_T_WEBP || t == HISN_T_TIFF_DNG, font = t == HISN_T_TTF || t == HISN_T_OTF || t == HISN_T_TTC;
        hisn_verdict v = d.length ? hisn_verify_image(b, d.length) : HISN_OK;
        if (v == HISN_OK && d.length) v = hisn_verify_font(b, d.length);
        if (!d) { unreadable = YES; verdict = @"unreadable"; text = e ?: @"cannot be read"; }
        else if (v == HISN_REJECT_LIMITS) { rejected = YES; verdict = @"too_complex"; text = @"REJECTED, too complex to check completely; it may be harmless"; }
        else if (v != HISN_OK) { rejected = YES; verdict = @"rejected"; text = [NSString stringWithFormat:@"REJECTED, matches a known malicious structure (%s)", hisn_verdict_name(v)]; }
        else if (image || font) { verdict = @"no_match"; text = @"no known malicious structure found"; }
        else { verdict = @"not_inspected"; text = @"this file type is not inspected"; }
        [rows addObject:@{@"file": f, @"verdict": verdict, @"text": text}];
        NSString *line = d ? [NSString stringWithFormat:@"%@: %@", f, text] : text; // an error of HReadFile names the file itself
        // a file name can come from whoever sent the file, and it must not steer the terminal
        if (!json) HOut(@"%@", [[line componentsSeparatedByCharactersInSet:NSCharacterSet.controlCharacterSet] componentsJoinedByString:@"?"]);
    }
    if (json) HPrintJSON(@{@"files": rows});
    return rejected ? H_FINDINGS : unreadable ? H_FAIL : H_OK;
}
