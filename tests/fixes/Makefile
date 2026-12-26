# make test    runs the fixes of HisnFix on the Mac: their decisions with stand-in classes, and ordinary data with and
#              without them. The real system functions are only tested on an iPhone (tests/device).
CFLAGS = -g -O1 -Wall -Wextra -Werror -fsanitize=address,undefined -fno-sanitize-recover=all -I. -I../../fixes/brotli/include
FIXES  = $(wildcard ../../fixes/fix_*.c)
BROTLI = $(wildcard ../../fixes/brotli/common/*.c ../../fixes/brotli/dec/*.c)

test: build/test
	build/test
build/test: test.m substrate.h $(FIXES) $(BROTLI) ../../fixes/fix.h ../../shared/hisn_fixes.h ../../shared/hisn_symcache.h ../../shared/hisn_symcache.c Makefile
	@mkdir -p build
	@for f in $(BROTLI); do xcrun --sdk macosx clang -O2 -w -I../../fixes/brotli/include -c $$f -o build/brotli_$$(basename $$f .c).o & done; wait
	xcrun --sdk macosx clang $(CFLAGS) -fobjc-arc -Wl,-export_dynamic test.m $(FIXES) ../../shared/hisn_symcache.c build/brotli_*.o -framework Foundation -framework CoreGraphics -framework Security -lcompression -lsqlite3 -o $@
clean:
	rm -rf build
.PHONY: test clean
