#import "HisnProbe.h"
#import "HisnMonitor.h"
#import <WebKit/WebKit.h>
#import <dlfcn.h>

enum { PATIENCE = 30 }; // seconds; the page itself gives up on a single answer after 2.5

@interface HisnProbe () <WKNavigationDelegate>
@end

@implementation HisnProbe {
    WKWebView *_page;
    void (^_done)(NSArray<NSString *> *);
}

- (void)finish:(NSArray<NSString *> *)lines {
    void (^done)(NSArray<NSString *> *) = _done;
    _done = nil;
    _page.navigationDelegate = nil;
    if (done) done(lines);
}

- (void)stop {
    [_page removeFromSuperview];
    _page = nil;
}

// WebKit is loaded only here, so the other pages of Hisn do not need its memory.
- (void)runIn:(UIView *)view done:(void (^)(NSArray<NSString *> *))done {
    _done = [done copy];
    dlopen("/System/Library/Frameworks/WebKit.framework/WebKit", RTLD_LAZY);
    WKWebViewConfiguration *c = [NSClassFromString(@"WKWebViewConfiguration") new];
    NSString *file = [[NSBundle bundleForClass:self.class] pathForResource:@"probe" ofType:@"html"];
    NSString *html = file ? [NSString stringWithContentsOfFile:file encoding:NSUTF8StringEncoding error:NULL] : nil;
    if (!c || !html) { [self finish:nil]; return; }
    c.websiteDataStore = [NSClassFromString(@"WKWebsiteDataStore") nonPersistentDataStore];
    _page = [[NSClassFromString(@"WKWebView") alloc] initWithFrame:CGRectMake(0, 0, 1, 1) configuration:c];
    _page.navigationDelegate = self;
    _page.accessibilityElementsHidden = YES;
    _page.userInteractionEnabled = NO;
    [view insertSubview:_page atIndex:0]; // a page that is not in a window gets no time
    [_page loadHTMLString:html baseURL:[NSURL URLWithString:@"https://hisn.invalid/"]]; // some features exist only for a secure address; this one leads nowhere
    __weak HisnProbe *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, PATIENCE * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [weakSelf finish:nil]; });
}

- (void)webView:(WKWebView *)page didFinishNavigation:(WKNavigation *)__unused n {
    __weak HisnProbe *weakSelf = self;
    [page callAsyncJavaScript:@"return await hisn()" arguments:nil inFrame:nil inContentWorld:[NSClassFromString(@"WKContentWorld") pageWorld] completionHandler:^(id answer, NSError *__unused e) { [weakSelf finish:HisnProbeLines(answer)]; }];
}
- (void)webView:(WKWebView *)__unused page didFailProvisionalNavigation:(WKNavigation *)__unused n withError:(NSError *)__unused e { [self finish:nil]; }
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)__unused page { [self finish:@[@"web-stopped yes"]]; }
@end
