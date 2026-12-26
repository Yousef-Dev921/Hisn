#import "HRemote.h"
#import <unistd.h>

extern kern_return_t mach_vm_read_overwrite(vm_map_t, mach_vm_address_t, mach_vm_size_t, mach_vm_address_t, mach_vm_size_t *);
extern kern_return_t mach_vm_region(vm_map_t, mach_vm_address_t *, mach_vm_size_t *, vm_region_flavor_t, vm_region_info_t, mach_msg_type_number_t *, mach_port_t *);
enum { MAX_IMAGES = 4096 };
#define ADDRESS_BITS 0x00007fffffffffffULL                 // drops pointer signatures

// A read-only port: hisnctl looks at other processes and never needs to change one.
extern kern_return_t task_read_for_pid(mach_port_name_t, int, mach_port_name_t *);
task_t HRemoteOpen(pid_t pid) {
    task_t t = MACH_PORT_NULL;
    return task_read_for_pid(mach_task_self(), pid, &t) == KERN_SUCCESS ? t : MACH_PORT_NULL;
}
void HRemoteClose(task_t t) { if (t != MACH_PORT_NULL) mach_port_deallocate(mach_task_self(), t); }

BOOL HRemoteRead(task_t t, uint64_t addr, void *out, size_t len) {
    mach_vm_size_t got = 0;
    return mach_vm_read_overwrite(t, addr & ADDRESS_BITS, len, (mach_vm_address_t)(uintptr_t)out, &got) == KERN_SUCCESS && got == len;
}

static NSString *remoteString(task_t t, uint64_t addr) {
    addr &= ADDRESS_BITS;
    char buf[1025]; size_t off = 0;
    while (off < 1024) { // never cross into a page that may be unmapped
        size_t n = MIN((size_t)(vm_page_size - ((addr + off) & (vm_page_size - 1))), 1024 - off);
        if (!HRemoteRead(t, addr + off, buf + off, n)) return nil;
        if (memchr(buf + off, 0, n)) return @(buf);
        off += n;
    }
    return nil;
}

NSArray<NSDictionary *> *HRemoteImages(task_t task, NSUInteger *unreadable) {
    if (task == MACH_PORT_NULL) return nil;
    for (int attempt = 0; attempt < 5; attempt++) {
        struct task_dyld_info info; mach_msg_type_number_t cnt = TASK_DYLD_INFO_COUNT;
        if (task_info(task, TASK_DYLD_INFO, (task_info_t)&info, &cnt) != KERN_SUCCESS || !info.all_image_info_addr) return nil;
        // Only the stable head of dyld_all_image_infos: version, count, array pointer.
        struct { uint32_t version, count; uint64_t array; } head;
        if (!HRemoteRead(task, info.all_image_info_addr, &head, sizeof head)) return nil;
        if (!head.array || !head.count || head.count > MAX_IMAGES) { usleep(20000); continue; } // dyld is updating it
        struct { uint64_t load, path, mod; } *arr = calloc(head.count, sizeof *arr);
        NSMutableArray *out = nil;
        if (arr && HRemoteRead(task, head.array, arr, head.count * sizeof *arr)) {
            out = [NSMutableArray array];
            for (uint32_t i = 0; i < head.count; i++) {
                NSString *p = remoteString(task, arr[i].path);
                if (p.length) [out addObject:@{@"path": p, @"load": @(arr[i].load & ADDRESS_BITS)}]; else (*unreadable)++;
            }
        }
        free(arr);
        if (out) return out;
    }
    return nil;
}

int HRemoteWritableCode(task_t task) {
    if (task == MACH_PORT_NULL) return -1;
    int found = 0;
    mach_vm_address_t at = 0; mach_vm_size_t size = 0;
    for (int i = 0; i < 500000; i++, at += size) {
        vm_region_basic_info_data_64_t info; mach_msg_type_number_t cnt = VM_REGION_BASIC_INFO_COUNT_64; mach_port_t obj = MACH_PORT_NULL;
        kern_return_t kr = mach_vm_region(task, &at, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &cnt, &obj);
        if (kr == KERN_INVALID_ADDRESS) return i ? found : -1; // past the last region
        if (kr != KERN_SUCCESS) return -1;
        if ((info.protection & VM_PROT_WRITE) && (info.protection & VM_PROT_EXECUTE)) found++;
    }
    return -1;
}
