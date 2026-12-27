// Asks a web page inside Settings, without a network, which web features exist on this iOS at the present settings.
#import <UIKit/UIKit.h>

// The web page stays open in `view` until -stop. `done` gets the lines for the report ("web-on ...", "web-off ...", "web-odd ..."), or nil if the page gave no answer.
@interface HisnProbe : NSObject
- (void)runIn:(UIView *)view done:(void (^)(NSArray<NSString *> *lines))done;
- (void)stop; // removes the web page; for a probe that is replaced by a new one
@end
