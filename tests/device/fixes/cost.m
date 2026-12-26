// What HisnFix costs a process that uses the network and draws text. usage: cost HisnFix.dylib
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <mach/mach.h>
static long memory(void) { task_vm_info_data_t v; mach_msg_type_number_t n = TASK_VM_INFO_COUNT; task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&v, &n); return (long)v.phys_footprint; }
int main(int c, char **v) { @autoreleasepool {
    if (c < 2) return 2;
    dlopen("/usr/lib/libboringssl.dylib", RTLD_NOW); dlopen("/var/jb/usr/lib/libsubstrate.dylib", RTLD_NOW);
    [NSURLSession sharedSession]; [@"a" sizeWithAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:12]}];
    long a = memory(); void *h = dlopen(v[1], RTLD_NOW); long b = memory();
    printf("%ld KB, %s\n", (b - a) / 1024, h ? (char *)dlsym(h, "hisn_fix_state") : dlerror());
} }
