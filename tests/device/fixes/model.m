// Asks iOS's real thumbnail service for a picture of an ordinary 3D model that this program writes itself.
// usage: model   Expected: a picture at level 1; "no picture" from level 2 on, where Quick Look does not open 3D models.
#import <Foundation/Foundation.h>
#import <QuickLookThumbnailing/QuickLookThumbnailing.h>
#import <zlib.h>

static NSData *cube(void) {   // a .usdz file is a zip file without compression whose content starts at a multiple of 64
    NSData *d = [@"#usda 1.0\n(\n    defaultPrim = \"Box\"\n    upAxis = \"Y\"\n)\ndef Cube \"Box\"\n{\n    double size = 10\n    color3f[] primvars:displayColor = [(0.2, 0.5, 0.9)]\n}\n" dataUsingEncoding:NSUTF8StringEncoding];
    uint32_t crc = (uint32_t)crc32(0, d.bytes, (uInt)d.length), n = (uint32_t)d.length, zero = 0;
    NSMutableData *z = [NSMutableData data];
    void (^u16)(uint16_t) = ^(uint16_t v) { [z appendBytes:&v length:2]; };
    void (^u32)(uint32_t) = ^(uint32_t v) { [z appendBytes:&v length:4]; };
    const char *name = "box.usda"; uint16_t l = (uint16_t)strlen(name), pad = (uint16_t)(64 - 30 - l);
    u32(0x04034b50); u16(20); u16(0); u16(0); u16(0); u16(0x21); u32(crc); u32(n); u32(n); u16(l); u16(pad);
    [z appendBytes:name length:l]; u16(0x1986); u16((uint16_t)(pad - 4)); for (int i = 0; i < pad - 4; i++) [z appendBytes:&zero length:1];
    [z appendData:d];
    uint32_t at = (uint32_t)z.length;
    u32(0x02014b50); u16(20); u16(20); u16(0); u16(0); u16(0); u16(0x21); u32(crc); u32(n); u32(n); u16(l); u16(0); u16(0); u16(0); u16(0); u32(0); u32(0);
    [z appendBytes:name length:l];
    uint32_t size = (uint32_t)z.length - at;
    u32(0x06054b50); u16(0); u16(0); u16(1); u16(1); u32(size); u32(at); u16(0);
    return z;
}

int main(void) { @autoreleasepool {
    NSURL *u = [NSURL fileURLWithPath:[NSString stringWithFormat:@"/var/mobile/Documents/hisn-%u.usdz", arc4random()]];
    if (![cube() writeToURL:u atomically:YES]) { puts("cannot write the test file"); return 2; }
    QLThumbnailGenerationRequest *r = [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:u size:CGSizeMake(200, 200) scale:1 representationTypes:QLThumbnailGenerationRequestRepresentationTypeThumbnail];
    dispatch_semaphore_t s = dispatch_semaphore_create(0);
    [QLThumbnailGenerator.sharedGenerator generateBestRepresentationForRequest:r completionHandler:^(QLThumbnailRepresentation *t, NSError *e) {
        if (t) printf("picture of %zu x %zu\n", CGImageGetWidth(t.CGImage), CGImageGetHeight(t.CGImage));
        else printf("no picture (%s %ld)\n", e.domain.UTF8String, (long)e.code);
        dispatch_semaphore_signal(s);
    }];
    if (dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 25 * NSEC_PER_SEC))) puts("no answer");
    [NSFileManager.defaultManager removeItemAtURL:u error:nil];
} }
