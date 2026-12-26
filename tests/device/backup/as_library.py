#!/usr/bin/env python3
"""Turns a copy of Apple's backup program into a library, so that backup.m can call its classes without making a backup.

usage: python3 -I as_library.py BackupAgent2 OUT.dylib     then: ldid -S OUT.dylib
Only the header changes: a library has a name instead of a start function, and no reserved first 4 GB.
"""
import struct
import sys

data = bytearray(open(sys.argv[1], "rb").read())
magic, cpu, sub, kind, count, size, flags, _ = struct.unpack_from("<8I", data)
assert magic == 0xFEEDFACF and kind == 2, "not a 64-bit program"
struct.pack_into("<I", data, 12, 6)                              # MH_EXECUTE -> MH_DYLIB
struct.pack_into("<I", data, 24, (flags & ~0x200000) | 0x100000)  # not PIE, no re-exports
at = 32
for _ in range(count):
    cmd, length = struct.unpack_from("<2I", data, at)
    if cmd == 0x19 and data[at + 8:at + 18] == b"__PAGEZERO":
        struct.pack_into("<2Q", data, at + 24, 0x100000000 - 0x4000, 0x4000)
    elif cmd == 0xE:                                             # LC_LOAD_DYLINKER -> LC_ID_DYLIB
        data[at:at + length] = struct.pack("<6I", 0xD, length, 24, 1, 0x10000, 0x10000) + b"/b.dyl\0".ljust(length - 24, b"\0")
    elif cmd == 0x80000028:                                      # LC_MAIN -> a command that dyld skips
        struct.pack_into("<I", data, at, 0x28)
    at += length
open(sys.argv[2], "wb").write(data)
