// Ordinary data must give the same result with and without HisnFix: downloads in three formats and text in four fonts.
// usage: same FOLDER [HisnFix.dylib]   FOLDER holds page.txt, page.br and page.gz. Speed and state go to stderr.
#import <CommonCrypto/CommonDigest.h>
#import <CoreText/CoreText.h>
#import <UIKit/UIKit.h>
#import <arpa/inet.h>
#import <dlfcn.h>

static NSString *sum(NSData *d) {
    unsigned char h[32]; NSMutableString *s = [NSMutableString string];
    CC_SHA256(d.bytes, (CC_LONG)d.length, h);
    for (int i = 0; i < 8; i++) [s appendFormat:@"%02x", h[i]];
    return s;
}

// A web server for this program only: answers every request with one of the files.
static int serve(NSString *folder) {
    int s = socket(AF_INET, SOCK_STREAM, 0);
    struct sockaddr_in a = {.sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK)}; socklen_t n = sizeof a;
    if (bind(s, (struct sockaddr *)&a, n) || listen(s, 8) || getsockname(s, (struct sockaddr *)&a, &n)) return 0;
    [NSThread detachNewThreadWithBlock:^{
        for (int c; (c = accept(s, NULL, NULL)) >= 0; close(c)) @autoreleasepool {
            char q[4096] = "", name[32] = "";
            if (read(c, q, sizeof q - 1) <= 0 || sscanf(q, "GET /%31[a-z.]", name) != 1) continue;
            NSData *d = [NSData dataWithContentsOfFile:[folder stringByAppendingPathComponent:@(name)]];
            const char *kind = strstr(name, ".br") ? "Content-Encoding: br\r\n" : strstr(name, ".gz") ? "Content-Encoding: gzip\r\n" : "";
            NSMutableData *r = [[NSString stringWithFormat:@"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nConnection: close\r\n%sContent-Length: %lu\r\n\r\n", kind, (unsigned long)d.length] dataUsingEncoding:NSUTF8StringEncoding].mutableCopy;
            [r appendData:d];
            for (size_t at = 0; at < r.length;) { ssize_t w = write(c, (char *)r.bytes + at, r.length - at); if (w <= 0) break; at += (size_t)w; }
        }
    }];
    return ntohs(a.sin_port);
}

static NSString *load(int port, NSString *name) {
    __block NSString *out = @"no answer"; dispatch_semaphore_t s = dispatch_semaphore_create(0);
    NSURLSession *n = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration];
    [[n dataTaskWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"http://127.0.0.1:%d/%@", port, name]] completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
        (void)r; out = e ? [NSString stringWithFormat:@"error %ld", (long)e.code] : [NSString stringWithFormat:@"%lu bytes %@", (unsigned long)d.length, sum(d)];
        dispatch_semaphore_signal(s);
    }] resume];
    dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC));
    return out;
}

static NSString *text(CGFloat size, NSString *font) {
    size_t w = 1400, h = 400; NSMutableData *d = [NSMutableData dataWithLength:w * h];
    CGColorSpaceRef g = CGColorSpaceCreateDeviceGray(); CGContextRef c = CGBitmapContextCreate(d.mutableBytes, w, h, 8, w, g, 0);
    CGContextSetGrayFillColor(c, 1, 1); CGContextTranslateCTM(c, 0, 150);
    CTFontRef f = CTFontCreateWithName((__bridge CFStringRef)font, size, NULL);
    NSAttributedString *a = [[NSAttributedString alloc] initWithString:@"Hisn حصن 防护 Ağ ẞ@&%8 fi" attributes:@{(__bridge id)kCTFontAttributeName: (__bridge id)f, (__bridge id)kCTForegroundColorFromContextAttributeName: @YES}];
    CTLineRef l = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)a); CTLineDraw(l, c);
    CFRelease(l); CFRelease(f); CGContextRelease(c); CGColorSpaceRelease(g);
    return sum(d);
}

int main(int c, char **v) { @autoreleasepool {
    if (c < 2) return 2;
    const char *state = "without HisnFix";
    if (c > 2) { void *h = dlopen(v[2], RTLD_NOW); if (!h || !(state = dlsym(h, "hisn_fix_state"))) { puts(dlerror()); return 2; } }
    int port = serve(@(v[1]));
    for (NSString *n in @[@"page.txt", @"page.br", @"page.gz"]) printf("%s: %s\n", n.UTF8String, load(port, n).UTF8String);
    for (NSString *f in @[@"Helvetica", @"Menlo-Bold", @"GeezaPro", @"SnellRoundhand"]) for (NSNumber *s in @[@9, @17, @42, @120]) printf("%s %s: %s\n", f.UTF8String, s.stringValue.UTF8String, text(s.doubleValue, f).UTF8String);
    NSDate *t = NSDate.date;
    for (int i = 0; i < 300; i++) @autoreleasepool { text(11 + i * 0.13, @"Helvetica"); }
    fprintf(stderr, "300 lines of text: %.0f ms; %s\n", -t.timeIntervalSinceNow * 1000, state);
} }
