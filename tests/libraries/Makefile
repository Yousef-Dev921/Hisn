# make test    what the libraries do inside a process, on the Mac: the real sources of HisnFix, HisnWeb, HisnMedia,
#              the reader of the policy file, the image hooks and the check of server certificates. phone.h and small
#              stand-ins take the place of iOS. Nothing on the Mac is changed.
CFLAGS = -g -O1 -Wall -Wextra -Werror -Wno-unused-function -fsanitize=address,undefined -fno-sanitize-recover=all -I../fixes
LIBS   = -framework Foundation -framework CoreGraphics -framework ImageIO -framework Security
SOURCES = $(wildcard *.h ../../shared/*.[ch]) ../../fixes/HisnFix.c ../../fixes/fix.h ../../fixes/fix_tls.c ../../web/HisnWeb.c ../../media/HisnMedia.c ../fixes/substrate.h Makefile

test: build/policy build/fix build/web build/media build/imageio build/tls
	build/policy build
	build/fix
	build/web
	build/media
	build/tls
	build/imageio ../device/web/good.webp ../device/web/malformed.webp ../device/files/good.dng ../device/files/malformed.dng
build/imageio: EXTRA = ../../shared/hisn_verify.c
build/%: %.c $(SOURCES)
	@mkdir -p build
	xcrun --sdk macosx clang $(CFLAGS) $< $(EXTRA) $(LIBS) -o $@
build/%: %.m $(SOURCES)
	@mkdir -p build
	xcrun --sdk macosx clang $(CFLAGS) $< $(LIBS) -o $@
clean:
	rm -rf build
.PHONY: test clean
