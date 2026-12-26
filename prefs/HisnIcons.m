#import "HisnIcons.h"

// Every icon lives in a square of 24 by 24, y points down. A description is a list of words:
//   M x y | L x y | C x1 y1 x2 y2 x y | Z      lines and curves, as in SVG
//   O x y r | E x y rx ry | R x y w h r        circle, ellipse, rectangle with round corners
//   A x y r from to                            part of a circle, in degrees, clockwise from the right
//   S | F | X | x                              the path so far: stroke, fill, erase its area, erase along the line
//   w n | a n                                  line width, opacity
//   q | Q | K                                  save, restore, clip to the path so far
//   @name dx dy scale                          another icon at that place and size; its lines keep their width
#define FORT "M 3.5 3 L 7.5 3 L 7.5 6 L 10 6 L 10 3 L 14 3 L 14 6 L 16.5 6 L 16.5 3 L 20.5 3 L 20.5 12.3 C 20.5 16.6 16.5 19.5 12 21.2 C 7.5 19.5 3.5 16.6 3.5 12.3 Z "
#define TIERS(y) "a .3 " FORT "F a 1 q R 0 " y " 24 24 0 K " FORT "F Q w 1.3 M 2 8.4 L 22 8.4 x M 2 12.3 L 22 12.3 x M 2 16.2 L 22 16.2 x"
#define WINDOW "R 2.4 3.8 19.2 16.6 3 S M 2.4 8.4 L 21.6 8.4 S "
#define PAGE "M 14 2.8 L 6.8 2.8 C 5.5 2.8 4.6 3.7 4.6 5 L 4.6 19 C 4.6 20.3 5.5 21.2 6.8 21.2 L 17.2 21.2 C 18.5 21.2 19.4 20.3 19.4 19 L 19.4 8.2 Z S M 14 2.8 L 14 8.2 L 19.4 8.2 S "
#define PICTURE "R 2.8 4.2 18.4 15.6 2.8 S O 8 9 1.6 F M 3.6 17.2 L 8.6 12.8 L 12.4 16.4 S "
#define PADLOCK(x, y) "@padlock " x " " y " 1 "

static NSDictionary<NSString *, NSString *> *icons(void) {
    static NSDictionary *d;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ d = @{
        // The sign of Hisn: a shield with the top of a castle wall. Its forms tell the state.
        @"fort": @FORT "F M 9.4 16 L 9.4 12.4 C 9.4 11 10.6 9.9 12 9.9 C 13.4 9.9 14.6 11 14.6 12.4 L 14.6 16 Z X",
        @"fort.check": @FORT "F w 2.1 M 8 12.2 L 10.9 15.1 L 16.1 9.6 x",
        @"fort.warn": @FORT "F w 2.2 M 12 8.8 L 12 13 x O 12 16.4 1.3 X",
        @"fort.stop": @FORT "F w 2.1 M 9.2 9.4 L 14.8 15 x M 14.8 9.4 L 9.2 15 x",
        @"fort.off": @FORT "S w 4.6 M 3 21 L 21 3 x w 1.8 M 3.4 20.6 L 20.6 3.4 S",
        @"fort.wait": @FORT "S O 8.2 12 1.25 F O 12 12 1.25 F O 15.8 12 1.25 F",
        @"fort.broken": @FORT "F w 1.7 M 13.4 5 L 10.6 10 L 13.6 12.6 L 11 17 L 12 22 x",
        @"fort.info": @FORT "S O 12 9.2 1.2 F w 2 M 12 12.4 L 12 16 S",
        @"level1": @TIERS("16.2"), @"level2": @TIERS("12.3"), @"level3": @TIERS("8.4"), @"level4": @TIERS("0"),
        // Pages
        @"setup": @FORT "S O 12 9.7 2.3 F M 7.9 16 C 8.1 13.6 9.8 12.9 12 12.9 C 14.2 12.9 15.9 13.6 16.1 16 Z F",
        @"switches": @"R 2.8 3.8 18.4 7.2 3.6 S O 17.5 7.4 2 F R 2.8 13 18.4 7.2 3.6 S O 6.5 16.6 2 F",
        @"bug": @"E 12 14 4.7 6.4 F M 8.6 7.6 C 8.6 5.6 10.1 4.4 12 4.4 C 13.9 4.4 15.4 5.6 15.4 7.6 Z F w 1.2 M 12 9 L 12 21 x w 1.7 M 10 4.6 L 8.6 2.6 S M 14 4.6 L 15.4 2.6 S M 7 11.4 L 3.4 9.4 S M 17 11.4 L 20.6 9.4 S M 6.8 14.6 L 2.8 14.6 S M 17.2 14.6 L 21.2 14.6 S M 7.6 17.8 L 4.2 20.2 S M 16.4 17.8 L 19.8 20.2 S",
        @"apps": @"R 3 3 7.4 7.4 2.2 S R 13.6 3 7.4 7.4 2.2 S R 3 13.6 7.4 7.4 2.2 S w 2.2 M 13.8 17.8 L 16.2 20.2 L 21 14.8 S",
        @"search": @"O 10.4 10.4 7.4 S w 2.6 M 16.2 16.2 L 20.8 20.8 S E 10.4 11.2 2 2.7 F w 1.1 M 9 8 L 8 6.6 S M 11.8 8 L 12.8 6.6 S M 8.4 11.2 L 6 11.2 S M 12.4 11.2 L 14.8 11.2 S M 8.8 13 L 7 14.4 S M 12 13 L 13.8 14.4 S",
        @"summary": @"M 18.6 10.6 L 18.6 7.4 L 14 2.8 L 6.6 2.8 C 5.3 2.8 4.4 3.7 4.4 5 L 4.4 19 C 4.4 20.3 5.3 21.2 6.6 21.2 L 11 21.2 S M 8 8.6 L 12.4 8.6 S M 8 12.6 L 11.6 12.6 S w 2 M 17 21.4 L 17 14.6 S M 13.6 17.6 L 17 14.2 L 20.4 17.6 S",
        @"calendar": @"R 2.8 4.4 18.4 16.8 2.8 S M 2.8 9.6 L 21.2 9.6 S M 7.8 2.4 L 7.8 6 S M 16.2 2.4 L 16.2 6 S O 7.8 13.6 1.2 F O 12 13.6 1.2 F O 16.2 13.6 1.2 F O 7.8 17.4 1.2 F O 12 17.4 1.2 F",
        @"restart": @"w 2 A 12 12.4 8.4 20 318 S M 18.6 2.6 L 18.6 7 L 14.2 7 S",
        // Things that a protection is about
        @"window": @WINDOW,
        @"padlock": @"R -3.3 0 6.6 5.2 1.2 F w 1.5 M -2 .4 L -2 -1.2 C -2 -2.4 -1.1 -3.2 0 -3.2 C 1.1 -3.2 2 -2.4 2 -1.2 L 2 .4 S",
        @"cube": @"M 12 2.8 L 20.2 7.4 L 20.2 16.6 L 12 21.2 L 3.8 16.6 L 3.8 7.4 Z S M 3.8 7.4 L 12 12 L 20.2 7.4 S M 12 12 L 12 21.2 S",
        @"target": @"O 12 9.4 2.7 F M 6.8 17.6 C 7 14.5 9.2 13.4 12 13.4 C 14.8 13.4 17 14.5 17.2 17.6 Z F w 1.9 M 2.8 7.4 L 2.8 5.2 C 2.8 3.7 3.7 2.8 5.2 2.8 L 7.4 2.8 S M 16.6 2.8 L 18.8 2.8 C 20.3 2.8 21.2 3.7 21.2 5.2 L 21.2 7.4 S M 21.2 16.6 L 21.2 18.8 C 21.2 20.3 20.3 21.2 18.8 21.2 L 16.6 21.2 S M 7.4 21.2 L 5.2 21.2 C 3.7 21.2 2.8 20.3 2.8 18.8 L 2.8 16.6 S",
        @"web.speed": @WINDOW "A 12 17.2 5 180 360 S M 12 17 L 14.6 14 S O 12 17 1.1 F",
        @"web.simple": @WINDOW "M 6 12.4 L 18 12.4 S M 6 16.2 L 13 16.2 S",
        @"web.cube": @WINDOW "w 1.4 @cube 7.32 9.72 .39",
        @"web.calls": @WINDOW "R 6 11.4 7.6 6 1.5 F M 14.8 13.7 L 18.2 11.7 L 18.2 17.1 L 14.8 15.1 Z F",
        @"web.audio": @WINDOW "M 6.8 13.4 L 6.8 15.4 S M 9.4 11.8 L 9.4 17 S M 12 13 L 12 15.8 S M 14.6 11.4 L 14.6 17.4 S M 17.2 13.4 L 17.2 15.4 S",
        @"web.brush": @WINDOW "w 1.4 M 14.4 10.6 L 16.8 13 L 11 18.6 L 8.2 18.6 L 8.6 16.2 Z S M 12.7 12.3 L 15 14.7 S",
        @"web.motion": @WINDOW "O 15.4 14.6 2.9 F M 6 12.2 L 10 12.2 S M 7.4 14.8 L 10.4 14.8 S M 6 17.4 L 10 17.4 S",
        @"web.back": @WINDOW "w 1.8 M 6.8 14 L 13.8 14 C 16 14 17.4 15 17.4 17.6 S M 9.8 11 L 6.8 14 L 9.8 17 S",
        @"web.rare": @WINDOW "w 1.5 M 9.4 11 L 14.6 11 L 16.8 13.4 L 12 18 L 7.2 13.4 Z S M 7.4 13.4 L 16.6 13.4 S",
        @"web.lock": @WINDOW PADLOCK("12", "13"),
        @"file.cube": @PAGE "w 1.4 @cube 7.2 9.8 .4",
        @"file.code": @PAGE "w 1.6 M 9.4 12 L 7.4 14.4 L 9.4 16.8 S M 14.6 12 L 16.6 14.4 L 14.6 16.8 S M 12.9 11.6 L 11.1 17.2 S",
        @"math": @"w 1.9 M 2.8 13.4 L 5.4 12.2 L 8.8 19.8 L 12.4 4.4 L 21.2 4.4 S M 14 10 L 19.8 17.6 S M 19.8 10 L 14 17.6 S",
        @"pass": @"R 4 2.8 16 18.4 2.8 S M 8 6.6 L 13.4 6.6 S w 1.4 M 4 10.2 L 20 10.2 S w 1.2 M 7.8 13.4 L 7.8 17.6 S w 2.4 M 10.6 14 L 10.6 17 S w 1.2 M 13.2 13.4 L 13.2 17.6 S w 2 M 15.9 13.8 L 15.9 17.2 S",
        @"chip": @"R 6 6 12 12 2.2 S R 9.6 9.6 4.8 4.8 1 F M 9 6 L 9 2.6 S M 15 6 L 15 2.6 S M 9 18 L 9 21.4 S M 15 18 L 15 21.4 S M 6 9 L 2.6 9 S M 6 15 L 2.6 15 S M 18 9 L 21.4 9 S M 18 15 L 21.4 15 S",
        @"phone.lock": @"R 5.8 2.4 12.4 19.2 3 S " PADLOCK("12", "11.4"),
        @"drop.ask": @"A 11 11.4 8.4 128 412 S A 11 11.4 4.6 128 412 S O 11 11.4 1.5 F O 17.6 17.4 5.8 X O 17.6 17.4 4.6 F w 1.4 M 16.1 16.2 C 16.1 15.2 16.8 14.7 17.6 14.7 C 18.5 14.7 19.1 15.3 19.1 16.1 C 19.1 17.2 17.6 17.2 17.6 18.3 x O 17.6 20 .8 X",
        @"phone.down": @"M 9 2.4 L 8.6 2.4 C 6.8 2.4 5.8 3.4 5.8 5.2 L 5.8 18.8 C 5.8 20.6 6.8 21.6 8.6 21.6 L 15.4 21.6 C 17.2 21.6 18.2 20.6 18.2 18.8 L 18.2 5.2 C 18.2 3.4 17.2 2.4 15.4 2.4 L 15 2.4 S w 1.9 M 12 2.4 L 12 14 S M 8.9 11 L 12 14.2 L 15.1 11 S",
        @"phone.check": @"R 5.8 2.4 12.4 19.2 3 S w 1.9 M 9 12 L 11.3 14.3 L 15.2 9.8 S",
        @"picture.common": @PICTURE "O 18 17.6 5.4 X O 18 17.6 4.2 F w 1.5 M 16.1 17.7 L 17.5 19.1 L 20 16.4 x",
        @"picture.check": @PICTURE "O 16.8 16.4 5.4 X O 16.6 16.2 3.6 S w 2.2 M 19.4 19 L 21.8 21.4 S",
        @"certificate": @"R 2.6 3.6 18.8 13.4 2.4 S M 6.4 7.8 L 13.4 7.8 S M 6.4 11.4 L 10.4 11.4 S O 16.8 13.6 4.6 X R 13.6 14 6.4 8 0 X O 16.8 13.4 3.2 F M 14.8 16 L 14.8 22 L 16.8 20.4 L 18.8 22 L 18.8 16 Z F",
        @"squeeze": @"w 1.9 M 3 12 L 21 12 S M 12 2.4 L 12 8.2 S M 9 5.6 L 12 8.6 L 15 5.6 S M 12 21.6 L 12 15.8 S M 9 18.4 L 12 15.4 L 15 18.4 S",
        @"letter": @"M 5 19 L 12 4.6 L 19 19 S M 7.6 13.8 L 16.4 13.8 S R 3.2 17.2 3.6 3.6 .8 F R 17.2 17.2 3.6 3.6 .8 F R 10.2 2.8 3.6 3.6 .8 F",
        @"bubble.again": @"M 6.6 17.6 L 5.8 21.4 L 10.8 18.2 L 15.6 18.2 C 19.2 18.2 21.4 15.6 21.4 10.8 C 21.4 6 19.2 3 15.6 3 L 8.4 3 C 4.8 3 2.6 6 2.6 10.8 C 2.6 14.6 4 16.8 6.6 17.6 Z S w 1.6 A 12 11 3.7 20 316 S M 15 5.8 L 15 8.5 L 12.3 8.5 S",
        @"plug": @"R 9.2 2.6 5.6 6 1 S R 7.4 8.4 9.2 8.6 2 F w 2 M 12 17 L 12 21.6 S",
        // Small ones for the first question page and for About
        @"clock": @"O 12 12 9.2 S w 2 M 12 6.8 L 12 12 L 15.6 14 S",
        @"confirm": @"O 12 12 9.8 F w 2.2 M 7.6 12.2 L 10.6 15.2 L 16.4 9.2 x",
        @"undo": @"w 2 M 4 8.8 L 14.8 8.8 C 18.2 8.8 20.6 11 20.6 14.1 C 20.6 17.2 18.2 19.4 14.8 19.4 L 8 19.4 S M 8.2 4.6 L 4 8.8 L 8.2 13 S",
        @"code": @"w 2 M 8 6.8 L 2.8 12 L 8 17.2 S M 16 6.8 L 21.2 12 L 16 17.2 S M 13.8 4.6 L 10.2 19.4 S",
        @"x": @"w 1.7 M 3.6 3.6 L 8.6 3.6 L 20.4 20.4 L 15.4 20.4 Z S M 19.4 3.6 L 13.2 10.7 S M 10.6 13.5 L 4.4 20.4 S",
        @"data": @"E 12 5.8 8.2 3.2 S M 3.8 5.8 L 3.8 18 C 3.8 19.9 7.4 21.4 12 21.4 C 16.6 21.4 20.2 19.9 20.2 18 L 20.2 5.8 S M 3.8 12 C 3.8 13.9 7.4 15.3 12 15.3 C 16.6 15.3 20.2 13.9 20.2 12 S",
        @"data.lock": @"E 11 5.6 7.6 3 S M 3.4 5.6 L 3.4 17.4 C 3.4 19.2 6.4 20.5 10.4 20.6 S M 18.6 5.6 L 18.6 9 S M 3.4 11.6 C 3.4 13.3 6 14.5 9.8 14.7 S " PADLOCK("16.8", "15.8"),
        @"licence": @PAGE "M 8.2 12.6 L 15.8 12.6 S M 8.2 16.4 L 13 16.4 S",
    }; });
    return d;
}

NSArray<NSString *> *HisnIconNames(void) { return [icons().allKeys sortedArrayUsingSelector:@selector(compare:)]; }
BOOL HisnHasIcon(NSString *name) { return name && icons()[name]; }

static BOOL draw(CGContextRef c, NSString *name, CGFloat scale, CGFloat width, int depth) {
    static NSDictionary<NSString *, NSNumber *> *arguments;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ arguments = @{@"M": @2, @"L": @2, @"C": @6, @"Z": @0, @"O": @3, @"E": @4, @"R": @5, @"A": @5, @"S": @0, @"F": @0, @"X": @0, @"x": @0, @"w": @1, @"a": @1, @"q": @0, @"Q": @0, @"K": @0}; });
    if (!icons()[name] || depth > 2) return NO;
    NSArray<NSString *> *words = [[icons()[name] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet] componentsSeparatedByString:@" "];
    int saved = 0;
    for (NSUInteger i = 0; i < words.count;) {
        NSString *op = words[i++];
        BOOL other = [op hasPrefix:@"@"];
        NSNumber *count = other ? @3 : arguments[op];
        if (!count || i + count.unsignedIntegerValue > words.count) return NO;
        CGFloat n[6] = {0};
        for (NSUInteger k = 0; k < count.unsignedIntegerValue; k++) {
            NSScanner *s = [NSScanner scannerWithString:words[i++]];
            double v;
            if (![s scanDouble:&v] || !s.atEnd) return NO;
            n[k] = v;
        }
        if (other) {
            CGContextSaveGState(c);
            CGContextTranslateCTM(c, n[0], n[1]);
            CGContextScaleCTM(c, n[2], n[2]);
            BOOL ok = draw(c, [op substringFromIndex:1], scale * n[2], width, depth + 1);
            CGContextRestoreGState(c);
            if (!ok) return NO;
            continue;
        }
        BOOL erase = [op isEqual:@"X"] || [op isEqual:@"x"];
        if (erase) { CGContextSaveGState(c); CGContextSetBlendMode(c, kCGBlendModeClear); }
        if ([op isEqual:@"S"] || [op isEqual:@"x"]) CGContextSetLineWidth(c, width / scale);
        switch ([op characterAtIndex:0]) {
            case 'M': CGContextMoveToPoint(c, n[0], n[1]); break;
            case 'L': CGContextAddLineToPoint(c, n[0], n[1]); break;
            case 'C': CGContextAddCurveToPoint(c, n[0], n[1], n[2], n[3], n[4], n[5]); break;
            case 'Z': CGContextClosePath(c); break;
            case 'O': CGContextAddEllipseInRect(c, CGRectMake(n[0] - n[2], n[1] - n[2], 2 * n[2], 2 * n[2])); break;
            case 'E': CGContextAddEllipseInRect(c, CGRectMake(n[0] - n[2], n[1] - n[3], 2 * n[2], 2 * n[3])); break;
            case 'R': {
                CGPathRef r = CGPathCreateWithRoundedRect(CGRectMake(n[0], n[1], n[2], n[3]), n[4], n[4], NULL);
                CGContextAddPath(c, r);
                CGPathRelease(r);
                break;
            }
            case 'A': CGContextAddArc(c, n[0], n[1], n[2], n[3] * M_PI / 180, n[4] * M_PI / 180, 0); break;
            case 'S': case 'x': CGContextStrokePath(c); break;
            case 'F': case 'X': CGContextFillPath(c); break;
            case 'w': width = n[0]; break;
            case 'a': CGContextSetAlpha(c, n[0]); break;
            case 'q': CGContextSaveGState(c); saved++; break;
            case 'Q': if (!saved--) return NO; CGContextRestoreGState(c); break;
            case 'K': CGContextClip(c); break;
        }
        if (erase) CGContextRestoreGState(c);
    }
    return !saved && CGContextIsPathEmpty(c);
}

BOOL HisnDrawIcon(CGContextRef c, NSString *name, CGFloat side) {
    CGContextSaveGState(c);
    CGContextScaleCTM(c, side / 24, side / 24);
    CGContextSetLineCap(c, kCGLineCapRound);
    CGContextSetLineJoin(c, kCGLineJoinRound);
    BOOL ok = draw(c, name, 1, 1.8, 0);
    CGContextRestoreGState(c);
    return ok;
}
