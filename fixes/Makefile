export THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = HisnFix
HisnFix_FILES = HisnFix.c $(wildcard fix_*.c) ../shared/hisn_policy.c ../shared/hisn_symcache.c $(wildcard brotli/common/*.c) $(wildcard brotli/dec/*.c)
HisnFix_CFLAGS = -Os -Wall -Wextra -Werror -fvisibility=hidden -Ibrotli/include
ifdef HISN_TEST_POLICY
HisnFix_CFLAGS += -DHISN_POLICY_PATH='"$(HISN_TEST_POLICY)"'
endif
ifdef HISN_TEST_OS
HisnFix_CFLAGS += -DHISN_TEST_OS='"$(HISN_TEST_OS)"'
endif
HisnFix_FRAMEWORKS = CoreFoundation Security
HisnFix_LIBRARIES = substrate
include $(THEOS_MAKE_PATH)/tweak.mk
