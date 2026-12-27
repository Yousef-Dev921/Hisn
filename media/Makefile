export THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = HisnMedia
HisnMedia_FILES = HisnMedia.c ../shared/hisn_policy.c ../shared/hisn_imageio.c ../shared/hisn_verify.c
HisnMedia_CFLAGS = -Os -Wall -Wextra -Werror
HisnMedia_FRAMEWORKS = CoreFoundation CoreGraphics ImageIO
HisnMedia_LIBRARIES = substrate
include $(THEOS_MAKE_PATH)/tweak.mk
