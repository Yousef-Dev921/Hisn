// Read-only access to other processes.
#import <Foundation/Foundation.h>
#import <mach/mach.h>

task_t HRemoteOpen(pid_t pid);                             // MACH_PORT_NULL when refused
void HRemoteClose(task_t task);
BOOL HRemoteRead(task_t task, uint64_t addr, void *out, size_t len);
// [{path, load}] for every loaded image, or nil when the list cannot be read.
NSArray<NSDictionary *> *HRemoteImages(task_t task, NSUInteger *unreadable);
// Number of regions that are writable and executable at the same time; -1 when unknown.
int HRemoteWritableCode(task_t task);
