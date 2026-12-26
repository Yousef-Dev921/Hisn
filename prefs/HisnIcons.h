// Hisn's own icons, drawn from the short descriptions in HisnIcons.m. CoreGraphics only, so a Mac can draw them too.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NSArray<NSString *> *HisnIconNames(void);
BOOL HisnHasIcon(NSString *name);
// Into a square of this side, y pointing down, in the fill and stroke colour black. NO when the description is faulty.
BOOL HisnDrawIcon(CGContextRef c, NSString *name, CGFloat side);
