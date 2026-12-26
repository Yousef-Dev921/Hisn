// Asks IMTranscoderAgent for previews of local files; see README.md.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/message.h>
#import <dlfcn.h>
typedef struct { double maxPxWidth; CGSize min; double scale; BOOL sticker; BOOL up; } C;
int main(int c,char**v){@autoreleasepool{ __block int left=c-1;
 dlopen("/System/Library/PrivateFrameworks/IMTranscoding.framework/IMTranscoding",RTLD_NOW);
 id t=((id(*)(id,SEL))objc_msgSend)(NSClassFromString(@"IMTranscodeController"),sel_registerName("sharedInstance"));
 for(int i=1;i<c;i++){ NSURL*src=[NSURL fileURLWithPath:@(v[i])]; NSURL*dst=[NSURL fileURLWithPath:[NSString stringWithFormat:@"/var/mobile/tmp-hisn-prev-%d.png",i]];
  C k={600,{100,100},3,NO,NO};
  id blk=^(NSURL*u,CGSize z,id e){ printf("%-60s %s %.0fx%.0f\n",v[i],z.width>0?"preview":"refused",z.width,z.height); left--; if(!left)CFRunLoopStop(CFRunLoopGetMain()); };
  ((void(*)(id,SEL,id,id,C,id))objc_msgSend)(t,sel_registerName("generatePreview:previewURL:constraints:completionBlock:"),src,dst,k,blk);
  }
 CFRunLoopRunInMode(kCFRunLoopDefaultMode,8,false); printf("unanswered: %d\n",left);
 for(int i=1;i<c;i++)[NSFileManager.defaultManager removeItemAtPath:[NSString stringWithFormat:@"/var/mobile/tmp-hisn-prev-%d.png",i] error:nil];
}}
