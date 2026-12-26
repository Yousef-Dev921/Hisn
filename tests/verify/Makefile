# make test    corpus + structural + differential + timing tests, then the fuzz loop
SDK  ?= $(shell xcrun --sdk iphoneos --show-sdk-path)
WARN  = -std=c11 -Wall -Wextra -Werror
SRC   = ../../shared/hisn_verify.c
HDR   = ../../shared/hisn_verify.h
BREW ?= /opt/homebrew
SECS ?= 12
SEEDS ?= 1 2 3 4 5 6
# libwebp, when installed, is the oracle: whatever it decodes, Hisn must accept.
ifneq ($(wildcard $(BREW)/include/webp/decode.h),)
WEBP = -DHAVE_WEBP -I$(BREW)/include -L$(BREW)/lib -lwebp
endif

test: build/test build/speed build/corpus/.done ios
	build/test check build/corpus
	build/speed speed build/corpus
	@set -e; pids=; for s in $(SEEDS); do build/test fuzz build/corpus $$s $(SECS) & pids="$$pids $$!"; done; for p in $$pids; do wait $$p; done
build/test: test.c $(SRC) $(HDR)
	@mkdir -p build
	clang $(WARN) -g -O1 -fsanitize=address,undefined -fno-sanitize-recover=all test.c $(SRC) $(WEBP) -o $@
build/speed: test.c $(SRC) $(HDR)
	@mkdir -p build
	clang $(WARN) -O2 test.c $(SRC) $(WEBP) -o $@
build/corpus/.done: gen.py
	python3 gen.py build/corpus && touch $@
ios:
	@mkdir -p build
	for a in arm64 arm64e; do xcrun -sdk iphoneos clang $(WARN) -O2 -arch $$a -miphoneos-version-min=15.0 -isysroot $(SDK) -c $(SRC) -o build/hisn_verify.$$a.o || exit 1; done
clean:
	rm -rf build
.PHONY: test ios clean
