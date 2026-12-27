export THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = HisnWeb
HisnWeb_FILES = HisnWeb.c ../shared/hisn_policy.c ../shared/hisn_symcache.c ../shared/hisn_imageio.c ../shared/hisn_verify.c
HisnWeb_CFLAGS = -Os -Wall -Wextra -Werror
HisnWeb_FRAMEWORKS = CoreFoundation CoreGraphics ImageIO
HisnWeb_LIBRARIES = substrate
include $(THEOS_MAKE_PATH)/tweak.mk
